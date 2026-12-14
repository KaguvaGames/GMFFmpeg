#include "ff_player.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>

namespace gmff {

static constexpr double kAudioAhead = 0.25;        // seconds of finished sound kept ready
static constexpr std::size_t kMaxPacketBytes = 48u * 1024u * 1024u;

Player::Player(int id, PlayerConfig config, gm::wire::GMFunction callback)
    : id_(id), cfg_(std::move(config)), callback_(std::move(callback))
{
    playing_ = cfg_.autoplay;
    loop_ = cfg_.loop;
    rate_ = std::clamp(cfg_.rate, 0.25, 4.0);
    volume_ = std::clamp(cfg_.volume, 0.0, 4.0);
    frozen_ = anchorClock_ = std::max(0.0, cfg_.start);
}

Player::~Player()
{
    silence();
    abort_ = true;
    controlCv_.notify_all();
    vq_.cv.notify_all();
    aq_.cv.notify_all();
    picCv_.notify_all();
    if (demux_.joinable()) demux_.join();
    if (videoThread_.joinable()) videoThread_.join();
    if (audioThread_.joinable()) audioThread_.join();
    vdec_.reset();
    adec_.reset();
    av_buffer_unref(&hwDevice_);
}

void Player::start() { demux_ = std::thread([this] { demuxMain(); }); }

void Player::silence()
{
    silent_ = true;
    {
        std::lock_guard<std::mutex> lock(callbackMutex_);
        callback_ = nullptr;
    }
    std::shared_ptr<AudioSource> s;
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        if (soundAttached_) { s = sound_; soundAttached_ = false; }
    }
    if (s) audioDetach(s);
}

void Player::send(Event type, double position, Err error, const std::string& message, bool withInfo)
{
    gm_structs::FFmpegPlayerEvent e{};
    e.player = id_;
    e.type = type;
    e.error = static_cast<std::int32_t>(error);
    e.message = message;
    e.position = position;
    if (withInfo) e.info = info();
    std::lock_guard<std::mutex> lock(callbackMutex_);
    if (callback_ && !silent_) callback_.call(e);
}

void Player::failWith(Err e, const std::string& message)
{
    if (abort_) return;
    fail(e, message);
    failed_ = true;
    playing_ = false;
    updateRunning();
    send(Event::Error, position(), e, message);
}

gm_structs::FFmpegMediaInfo Player::info()
{
    std::lock_guard<std::mutex> lock(infoMutex_);
    return info_;
}

// ---------------------------------------------------------------------------------------------------------------------
// Clock
// ---------------------------------------------------------------------------------------------------------------------
double Player::masterLocked(double now)
{
    if (!running_) return frozen_;
    double c = 0;
    if (soundAttached_)
    {
        if (sound_->clock(now, c))
        {
            if (c > anchorClock_) { anchorClock_ = c; anchorTime_ = now; return c; }
            // Not moving: the device has not caught up yet, or there is no sound ready. Only when the sound is over
            // does the steady clock below go on from here
            if (!(audioDone_ && sound_->empty())) { anchorTime_ = now; return anchorClock_; }
        }
        else if (!audioDone_) { anchorTime_ = now; return anchorClock_; }
    }
    return anchorClock_ + (now - anchorTime_) * rate_;
}

double Player::master(double now)
{
    std::lock_guard<std::mutex> lock(clockMutex_);
    return masterLocked(now);
}

void Player::updateRunning()
{
    std::lock_guard<std::mutex> lock(clockMutex_);
    const bool want = playing_ && !waiting_ && !buffering_ && !ended_ && !failed_;
    if (want != running_)
    {
        const double now = nowSeconds();
        if (running_) { frozen_ = masterLocked(now); running_ = false; }
        else { anchorClock_ = frozen_; anchorTime_ = now; running_ = true; }
    }
    if (sound_) sound_->setPlaying(want);
}

double Player::segmentStart(double clock)
{
    double s = 0;
    for (const double r : rounds_)
        if (r <= clock + 1e-6) s = r;
    return s;
}

double Player::position()
{
    std::lock_guard<std::mutex> lock(clockMutex_);
    const double c = masterLocked(nowSeconds());
    double p = c - segmentStart(c);
    const double d = duration_;
    if (d > 0) p = ended_ ? d : std::min(p, d);
    return std::max(0.0, p);
}

State Player::state()
{
    if (failed_) return State::Failed;
    if (!opened_) return State::Opening;
    if (ended_) return State::Ended;
    if (!playing_) return State::Paused;
    return buffering_ ? State::Buffering : State::Playing;
}

// ---------------------------------------------------------------------------------------------------------------------
// Calls from the game
// ---------------------------------------------------------------------------------------------------------------------
void Player::play()
{
    if (failed_) return;
    if (ended_) seek(0, true);
    else if (stepped_) { const double p = position(); seek(p, true); }   // the sound did not step along
    stepped_ = false;
    playing_ = true;
    updateRunning();
}

void Player::pause()
{
    playing_ = false;
    updateRunning();
}

void Player::seek(double seconds, bool accurate)
{
    double t = std::max(0.0, seconds);
    if (duration_ > 0) t = std::min(t, duration_.load());
    {
        std::lock_guard<std::mutex> lock(controlMutex_);
        seekRequest_ = Seek{ t, accurate };
    }
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        waiting_ = true;
        ended_ = false;
        running_ = false;
        frozen_ = anchorClock_ = t;
        rounds_.assign(1, 0.0);
        roundsPassed_ = 0;
        if (sound_) sound_->setPlaying(false);
    }
    stepped_ = false;
    controlCv_.notify_all();
}

int Player::step()
{
    if (!opened_) return fail(Err::NotReady, "The player is still opening");
    if (vIndex_ < 0) return fail(Err::NoVideo, "The file has no pictures");
    if (playing_) return fail(Err::InvalidArgument, "ffmpeg_player_step works while paused");
    std::lock_guard<std::mutex> lock(picMutex_);
    showNext_ = true;
    stepped_ = true;
    return 0;
}

void Player::setRate(double rate)
{
    std::lock_guard<std::mutex> lock(clockMutex_);
    const double now = nowSeconds();
    if (running_) { anchorClock_ = masterLocked(now); anchorTime_ = now; }
    rate_ = std::clamp(rate, 0.25, 4.0);
}

void Player::setVolume(double v)
{
    volume_ = std::clamp(v, 0.0, 4.0);
    std::lock_guard<std::mutex> lock(clockMutex_);
    if (sound_) sound_->setVolume(volume_);
}

gm_structs::FFmpegPlayerStats Player::stats()
{
    gm_structs::FFmpegPlayerStats s{};
    {
        std::lock_guard<std::mutex> lock(infoMutex_);
        s.video_decoder = vName_;
        s.audio_decoder = aName_;
        s.hardware = hwUsed_;
    }
    s.frames_decoded = decoded_;
    s.frames_shown = shown_;
    s.frames_dropped = dropped_;
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        s.frames_queued = static_cast<std::int32_t>(pictures_.size());
    }
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        if (sound_) { s.audio_queued = sound_->queuedSeconds(); s.audio_underruns = sound_->underruns(); }
    }
    s.sync_offset = syncOffset_;
    s.decode_ms = decodeMs_;
    return s;
}

int Player::update()
{
    const double now = nowSeconds();
    const double t = master(now);
    bool running;
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        running = running_;
    }
    PicturePtr next;
    bool forced = false;
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        if (pictures_.empty())
        {
            // Pictures come slower than they should and there is no sound to wait for them: let the clock wait
            if (running && !videoDone_ && vIndex_ >= 0 && t > lastQueuedEnd_ + 0.1)
            {
                std::lock_guard<std::mutex> clock(clockMutex_);
                if (!soundAttached_) { anchorClock_ = lastQueuedEnd_; anchorTime_ = now; }
            }
            return 0;
        }
        if (running)
        {
            while (pictures_.size() > 1 && pictures_[1]->clock <= t) { recycle(std::move(pictures_.front())); pictures_.pop_front(); ++dropped_; }
            if (pictures_.front()->clock > t + 0.002 && !showNext_) return 0;
        }
        else if (ended_)
        {
            while (pictures_.size() > 1) { recycle(std::move(pictures_.front())); pictures_.pop_front(); }
        }
        else if (!showNext_) return 0;
        forced = showNext_;
        showNext_ = false;
        next = std::move(pictures_.front());
        pictures_.pop_front();
    }
    picCv_.notify_all();
    if (!running && forced)
    {
        std::lock_guard<std::mutex> clock(clockMutex_);
        if (!running_ && !ended_ && (stepped_ || !seekAccurate_)) frozen_ = anchorClock_ = next->clock;
    }
    if (running && !forced) syncOffset_ = next->clock - t;
    const bool same = current_ && current_->sameLayout(*next);
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        if (current_) recycle(std::move(current_));
    }
    current_ = std::move(next);
    ++shown_;
    ++shownCount_;
    return same ? 1 : 3;
}

// ---------------------------------------------------------------------------------------------------------------------
// Packet queues
// ---------------------------------------------------------------------------------------------------------------------
void Player::push(Queue& q, Item&& item, double seconds)
{
    std::lock_guard<std::mutex> lock(q.m);
    if (item.pkt)
    {
        q.bytes += static_cast<std::size_t>(item.pkt->size) + sizeof(AVPacket);
        item.seconds = seconds;
        q.seconds += seconds;
    }
    q.q.push_back(std::move(item));
    q.cv.notify_one();
}

bool Player::pop(Queue& q, Item& out)
{
    std::unique_lock<std::mutex> lock(q.m);
    q.cv.wait(lock, [&] { return abort_ || !q.q.empty(); });
    if (abort_) return false;
    out = std::move(q.q.front());
    q.q.pop_front();
    if (out.pkt)
    {
        q.bytes -= static_cast<std::size_t>(out.pkt->size) + sizeof(AVPacket);
        q.seconds = q.q.empty() ? 0.0 : std::max(0.0, q.seconds - out.seconds);
    }
    lock.unlock();
    controlCv_.notify_one();
    return true;
}

void Player::flush(Queue& q)
{
    std::lock_guard<std::mutex> lock(q.m);
    q.q.clear();
    q.bytes = 0;
    q.seconds = 0;
}

double Player::queuedPacketSeconds()
{
    double r = 1e9;
    for (Queue* q : { vIndex_ >= 0 ? &vq_ : nullptr, aIndex_ >= 0 ? &aq_ : nullptr })
        if (q)
        {
            std::lock_guard<std::mutex> lock(q->m);
            r = std::min(r, q->seconds);
        }
    return r;
}

bool Player::queuesFull()
{
    const double want = in_.network() ? 8.0 : 1.5;
    std::size_t bytes = 0;
    bool all = true;
    for (Queue* q : { vIndex_ >= 0 ? &vq_ : nullptr, aIndex_ >= 0 ? &aq_ : nullptr })
        if (q)
        {
            std::lock_guard<std::mutex> lock(q->m);
            bytes += q->bytes;
            if (q->q.size() < 8 || q->seconds < want) all = all && q->q.size() >= 2000;
        }
    return all || bytes > kMaxPacketBytes;
}

// ---------------------------------------------------------------------------------------------------------------------
// Demux thread
// ---------------------------------------------------------------------------------------------------------------------
bool Player::openVideoDecoder(bool allowHardware)
{
    std::lock_guard<std::mutex> input(inputMutex_);
    AVStream* st = in_.fmt()->streams[vIndex_];
    const AVCodec* sw = softwareDecoder(st);
    keepAlpha_ = streamHasAlpha(st);
    std::string used;
    int err = 0;
    CodecPtr ctx;
    const std::int64_t area = static_cast<std::int64_t>(st->codecpar->width) * st->codecpar->height;
    // Small pictures decode faster on the CPU than it takes to fetch them back from the GPU
    const bool wantHw = allowHardware && !keepAlpha_ && cfg_.hardware != gm_enums::FFmpegHardware::Off
        && (cfg_.hardware == gm_enums::FFmpegHardware::Only || area >= 1280 * 720);
    if (wantHw)
    {
#if defined(__ANDROID__)
        const std::string name = std::string(avcodec_get_name(st->codecpar->codec_id)) + "_mediacodec";
        if (const AVCodec* mc = avcodec_find_decoder_by_name(name.c_str()))
        {
            ctx = openDecoder(st, mc, nullptr, nullptr, err);
            if (ctx) used = "mediacodec";
        }
#else
#if defined(_WIN32)
        const AVHWDeviceType type = AV_HWDEVICE_TYPE_D3D11VA;
#elif defined(__APPLE__)
        const AVHWDeviceType type = AV_HWDEVICE_TYPE_VIDEOTOOLBOX;
#else
        const AVHWDeviceType type = AV_HWDEVICE_TYPE_CUDA;
#endif
        hwFormat_ = AV_PIX_FMT_NONE;
        for (int i = 0; sw; ++i)
        {
            const AVCodecHWConfig* c = avcodec_get_hw_config(sw, i);
            if (!c) break;
            if ((c->methods & AV_CODEC_HW_CONFIG_METHOD_HW_DEVICE_CTX) && c->device_type == type) { hwFormat_ = c->pix_fmt; break; }
        }
        if (hwFormat_ != AV_PIX_FMT_NONE && (hwDevice_ || av_hwdevice_ctx_create(&hwDevice_, type, nullptr, nullptr, 0) >= 0))
        {
            ctx = openDecoder(st, sw, hwDevice_, &hwFormat_, err);
            if (ctx) used = av_hwdevice_get_type_name(type);
        }
#endif
    }
    if (!ctx) { hwFormat_ = AV_PIX_FMT_NONE; ctx = openDecoder(st, sw, nullptr, nullptr, err); }
    if (!ctx) return false;
    const AVRational fr = av_guess_frame_rate(in_.fmt(), st, nullptr);
    if (fr.num > 0 && fr.den > 0) vFrameDur_ = av_q2d(av_inv_q(fr));
    vdec_ = std::move(ctx);
    std::lock_guard<std::mutex> lock(infoMutex_);
    vName_ = vdec_->codec->name;
    hwUsed_ = used;
    return true;
}

bool Player::openStreams(std::string& message)
{
    vIndex_ = cfg_.video ? in_.videoStream() : -1;
    aIndex_ = -1;
    if (cfg_.audio)
    {
        const auto all = in_.audioStreams();
        if (cfg_.audioTrack >= 0 && cfg_.audioTrack < static_cast<int>(all.size())) aIndex_ = all[static_cast<std::size_t>(cfg_.audioTrack)];
        else aIndex_ = in_.defaultAudioStream();
    }
    if (vIndex_ >= 0)
    {
        rotation_ = rotationOf(in_.fmt()->streams[vIndex_]);
        if (!openVideoDecoder(true)) { message = "No decoder for the pictures"; vIndex_ = -1; }
    }
    if (aIndex_ >= 0)
    {
        AVStream* st = in_.fmt()->streams[aIndex_];
        int err = 0;
        adec_ = openDecoder(st, avcodec_find_decoder(st->codecpar->codec_id), nullptr, nullptr, err);
        auto source = std::make_shared<AudioSource>();
        source->setVolume(volume_);
        std::string why;
        if (!adec_) aIndex_ = -1;
        else if (silent_ || !audioAttach(source, why))
        {
            soundProblem_ = why;
            adec_.reset();
            aIndex_ = -1;
        }
        else
        {
            std::unique_lock<std::mutex> lock(clockMutex_);
            sound_ = source;
            soundAttached_ = true;
            if (silent_) { soundAttached_ = false; lock.unlock(); audioDetach(source); }
            lock = {};
            std::lock_guard<std::mutex> info(infoMutex_);
            aName_ = adec_->codec->name;
        }
    }
    discardOthers();
    if (vIndex_ < 0 && aIndex_ < 0)
    {
        if (!soundProblem_.empty()) message = soundProblem_;
        else if (message.empty()) message = "Nothing to play in " + cfg_.name;
        return false;
    }
    return true;
}

void Player::discardOthers()
{
    AVFormatContext* f = in_.fmt();
    for (int i = 0; i < static_cast<int>(f->nb_streams); ++i)
        f->streams[i]->discard = i == vIndex_ || i == aIndex_ ? AVDISCARD_DEFAULT : AVDISCARD_ALL;
    if (vIndex_ >= 0) vTb_ = f->streams[vIndex_]->time_base;
    if (aIndex_ >= 0) aTb_ = f->streams[aIndex_]->time_base;
    mediaStart_ = in_.startTime();
}

void Player::pushEnd()
{
    for (Queue* q : { vIndex_ >= 0 ? &vq_ : nullptr, aIndex_ >= 0 ? &aq_ : nullptr })
        if (q)
        {
            Item it;
            it.kind = Kind::End;
            it.serial = serial_;
            push(*q, std::move(it), 0);
        }
}

void Player::doSeek(const Seek& s)
{
    skipUntil_ = s.accurate ? s.time : -1.0;
    int r = in_.seek(s.time);
    if (r < 0)
    {
        std::string message;
        Err e;
        {
            std::lock_guard<std::mutex> lock(inputMutex_);
            e = in_.reopen(message);
        }
        if (e != Err::Ok) { failWith(e, message); return; }
        discardOthers();
        skipUntil_ = s.time;   // from the start: decode up to the time
    }
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        ++serial_;
        for (auto& p : pictures_) recycle(std::move(p));
        pictures_.clear();
        videoDone_ = vIndex_ < 0;
        audioDone_ = aIndex_ < 0;
        showNext_ = true;
        lastQueuedEnd_ = s.time;
        if (sound_) sound_->clear();
    }
    flush(vq_);
    flush(aq_);
    picCv_.notify_all();
    bool another;
    {
        std::lock_guard<std::mutex> lock(controlMutex_);
        another = seekRequest_.has_value();
    }
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        waiting_ = true;
        running_ = false;
        startClock_ = s.time;
        if (!another) { frozen_ = anchorClock_ = s.time; rounds_.assign(1, 0.0); roundsPassed_ = 0; }
        if (sound_) sound_->setPlaying(false);
    }
    seekAccurate_ = skipUntil_ >= 0;
    ended_ = false;
    demuxEof_ = false;
    roundStart_ = 0;
    roundEnd_ = 0;
    starvedSince_ = 0;
}

bool Player::loopBack()
{
    double len = roundEnd_;
    const double d = in_.duration();
    if (d > 0 && std::fabs(len - d) < 0.5) len = d;   // sound packets may reach a little past the real end
    if (len < 0.02) return false;
    if (in_.seek(0) < 0)
    {
        std::string message;
        std::unique_lock<std::mutex> lock(inputMutex_);
        const Err e = in_.reopen(message);
        lock.unlock();
        if (e != Err::Ok) { failWith(e, message); return false; }
        discardOthers();
    }
    roundStart_ = roundStart_ + len;
    roundEnd_ = 0;
    demuxEof_ = false;
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        rounds_.push_back(roundStart_);
        if (rounds_.size() > 256 && roundsPassed_ > 128)
        {
            rounds_.erase(rounds_.begin(), rounds_.begin() + 128);
            roundsPassed_ -= 128;
        }
    }
    for (Queue* q : { vIndex_ >= 0 ? &vq_ : nullptr, aIndex_ >= 0 ? &aq_ : nullptr })
        if (q)
        {
            Item it;
            it.kind = Kind::Loop;
            it.serial = serial_;
            it.offset = roundStart_;
            push(*q, std::move(it), 0);
        }
    return true;
}

void Player::tick()
{
    {
        std::lock_guard<std::mutex> lock(controlMutex_);
        if (seekRequest_) return;
    }
    const double now = nowSeconds();
    bool haveSound = false, soundEmpty = true;
    double soundQueued = 0;
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        haveSound = soundAttached_;
        if (haveSound) { soundEmpty = sound_->empty(); soundQueued = sound_->queuedSeconds(); }
    }
    std::size_t pics = 0;
    double firstClock = 0;
    bool shown;
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        pics = pictures_.size();
        shown = !showNext_;
        if (pics) firstClock = pictures_.front()->clock;
    }
    if (waiting_)
    {
        const bool vReady = vIndex_ < 0 || pics > 0 || videoDone_ || shown;
        const bool aReady = !haveSound || soundQueued >= 0.05 || audioDone_;
        if (!vReady || !aReady) return;
        {
            std::lock_guard<std::mutex> lock(clockMutex_);
            // A seek to the full picture before the time: start where the sound (or the picture) really begins
            double at = firstClock;
            const bool known = (haveSound && sound_->front(at)) || pics > 0;
            if (!seekAccurate_ && known) frozen_ = anchorClock_ = at;
            waiting_ = false;
        }
        updateRunning();
        if (seekPending_) { seekPending_ = false; send(Event::Seeked, position()); }
        return;
    }
    bool running;
    double t;
    int loops = 0;
    {
        std::lock_guard<std::mutex> lock(clockMutex_);
        running = running_;
        t = masterLocked(now);
        while (roundsPassed_ + 1 < rounds_.size() && t >= rounds_[roundsPassed_ + 1]) { ++roundsPassed_; ++loops; }
    }
    for (; loops > 0; --loops) send(Event::Looped, 0);

    if (in_.network())
    {
        const bool dry = haveSound ? soundEmpty && !audioDone_ : vIndex_ >= 0 && pics == 0 && !videoDone_;
        if (running && dry && !demuxEof_ && queuedPacketSeconds() < 0.1)
        {
            if (starvedSince_ <= 0) starvedSince_ = now;
            else if (now - starvedSince_ > 0.15) { buffering_ = true; updateRunning(); send(Event::BufferingStart, position()); }
        }
        else starvedSince_ = 0;
        if (buffering_ && (demuxEof_ || queuedPacketSeconds() >= 2.0)) { buffering_ = false; updateRunning(); send(Event::BufferingEnd, position()); }
    }

    if (running && demuxEof_ && !loop_ && videoDone_ && audioDone_ && soundEmpty)
    {
        double end;
        {
            std::lock_guard<std::mutex> lock(picMutex_);
            end = lastQueuedEnd_;
        }
        if (t >= end - 0.001)
        {
            ended_ = true;
            playing_ = false;
            updateRunning();
            send(Event::Ended, position());
        }
    }
}

void Player::demuxMain()
{
    std::string message;
    const Err e = in_.open(cfg_.path, message, &abort_, cfg_.timeout, cfg_.headers);
    if (e != Err::Ok) { failWith(e, message); return; }
    if (!openStreams(message)) { failWith(soundProblem_.empty() ? Err::UnsupportedFormat : Err::AudioDeviceFailed, message); return; }
    {
        auto i = in_.info();
        std::lock_guard<std::mutex> lock(infoMutex_);
        info_ = std::move(i);
    }
    duration_ = in_.duration();
    videoDone_ = vIndex_ < 0;
    audioDone_ = aIndex_ < 0;
    bool early = false;
    {
        std::lock_guard<std::mutex> lock(controlMutex_);
        early = seekRequest_.has_value();
    }
    if (!early && cfg_.start > 0) doSeek({ duration_ > 0 ? std::min(cfg_.start, duration_.load()) : cfg_.start, true });
    opened_ = true;
    if (vIndex_ >= 0) videoThread_ = std::thread([this] { videoMain(); });
    if (aIndex_ >= 0) audioThread_ = std::thread([this] { audioMain(); });
    send(Event::Opened, position(), soundProblem_.empty() ? Err::Ok : Err::AudioDeviceFailed, soundProblem_, true);

    PacketPtr pkt(av_packet_alloc());
    while (!abort_ && !failed_)
    {
        std::optional<Seek> s;
        {
            std::lock_guard<std::mutex> lock(controlMutex_);
            s.swap(seekRequest_);
        }
        if (s)
        {
            if (buffering_) { buffering_ = false; send(Event::BufferingEnd, s->time); }
            doSeek(*s);
            seekPending_ = true;
            if (failed_) break;
        }
        tick();
        if (demuxEof_ && loop_ && !ended_ && !loopBack()) { loop_ = false; pushEnd(); }
        if (demuxEof_ || ended_ || queuesFull())
        {
            std::unique_lock<std::mutex> lock(controlMutex_);
            if (!seekRequest_) controlCv_.wait_for(lock, std::chrono::milliseconds(8));
            continue;
        }
        const int r = in_.read(pkt.get());
        if (r == AVERROR(EAGAIN)) { std::this_thread::sleep_for(std::chrono::milliseconds(5)); continue; }
        if (r < 0)
        {
            if (abort_) break;
            if (r != AVERROR_EOF && in_.network()) { failWith(Err::Network, "The connection broke: " + avText(r)); break; }
            demuxEof_ = true;
            if (loop_) continue;
            pushEnd();
            continue;
        }
        const int index = pkt->stream_index;
        if (index != vIndex_ && index != aIndex_) { av_packet_unref(pkt.get()); continue; }
        const AVRational tb = in_.fmt()->streams[index]->time_base;
        double dur = pkt->duration > 0 ? static_cast<double>(pkt->duration) * av_q2d(tb) : index == vIndex_ ? vFrameDur_ : 0.02;
        if (pkt->pts != AV_NOPTS_VALUE)
            roundEnd_ = std::max(roundEnd_, static_cast<double>(pkt->pts) * av_q2d(tb) - in_.startTime() + dur);
        Item it;
        it.pkt.reset(av_packet_alloc());
        av_packet_move_ref(it.pkt.get(), pkt.get());
        it.serial = serial_;
        push(index == vIndex_ ? vq_ : aq_, std::move(it), std::min(dur, 1.0));
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Video thread
// ---------------------------------------------------------------------------------------------------------------------
void Player::recycle(PicturePtr p)
{
    if (p && sparePictures_.size() < 4) sparePictures_.push_back(std::move(p));
}

void Player::queuePicture(PicturePtr p, int serial)
{
    const std::size_t limit = static_cast<std::size_t>(cfg_.bufferFrames);
    std::unique_lock<std::mutex> lock(picMutex_);
    while (!abort_ && serial == serial_ && pictures_.size() >= limit)
    {
        picCv_.wait_for(lock, std::chrono::milliseconds(10));
        // Nobody takes pictures (a minimised game, another room): let the old ones go so the sound goes on
        lock.unlock();
        bool running;
        {
            std::lock_guard<std::mutex> clock(clockMutex_);
            running = running_;
        }
        const double t = master(nowSeconds());
        lock.lock();
        if (running && pictures_.size() >= limit && pictures_.back()->clock < t)
        {
            recycle(std::move(pictures_.front()));
            pictures_.pop_front();
            ++dropped_;
        }
    }
    if (abort_ || serial != serial_) { recycle(std::move(p)); return; }
    lastQueuedEnd_ = p->clock + p->duration;
    pictures_.push_back(std::move(p));
    vShown_ = true;
    lock.unlock();
    controlCv_.notify_one();
}

void Player::showDecoded(AVFrame* f, int serial, double& skip)
{
    const AVRational tb = vTb_;
    double pts = vNext_;
    if (f->best_effort_timestamp != AV_NOPTS_VALUE) pts = static_cast<double>(f->best_effort_timestamp) * av_q2d(tb) - mediaStart_;
    double dur = f->duration > 0 ? static_cast<double>(f->duration) * av_q2d(tb) : vFrameDur_;
    if (dur <= 0 || dur > 10) dur = vFrameDur_;
    vNext_ = pts + dur;
    ++decoded_;
    if (skip >= 0 && pts + dur <= skip + 1e-4)
    {
        if (!skipped_) skipped_.reset(av_frame_alloc());
        av_frame_unref(skipped_.get());
        av_frame_ref(skipped_.get(), f);
        return;
    }
    skip = -1;
    PicturePtr p;
    std::size_t queued;
    {
        std::lock_guard<std::mutex> lock(picMutex_);
        if (serial != serial_) return;
        queued = pictures_.size();
        if (!sparePictures_.empty()) { p = std::move(sparePictures_.back()); sparePictures_.pop_back(); }
    }
    const double clock = std::max(0.0, pts) + vOffset_;
    if (queued > 0 && f != late_.get())   // already over: not worth converting
    {
        std::unique_lock<std::mutex> lock(clockMutex_);
        const bool late = running_ && clock + dur < masterLocked(nowSeconds()) - 0.02;
        lock.unlock();
        if (late)
        {
            ++dropped_;
            if (!late_) late_.reset(av_frame_alloc());   // if it was the last one, drain() shows it after all
            av_frame_unref(late_.get());
            av_frame_ref(late_.get(), f);
            lateNext_ = pts;
            std::lock_guard<std::mutex> pics(picMutex_);
            if (p) recycle(std::move(p));
            return;
        }
        if (late_) av_frame_unref(late_.get());
    }
    // Android's MediaCodec does not say which colours a picture uses: what the file says then
    const AVCodecParameters* par = in_.fmt()->streams[vIndex_]->codecpar;
    if (f->colorspace == AVCOL_SPC_UNSPECIFIED) f->colorspace = par->color_space;
    if (f->color_range == AVCOL_RANGE_UNSPECIFIED) f->color_range = par->color_range;
    const double t0 = nowSeconds();
    FramePtr system;
    const AVFrame* src = f;
    if (hwFormat_ != AV_PIX_FMT_NONE && f->format == hwFormat_)
    {
        system.reset(av_frame_alloc());
        if (av_hwframe_transfer_data(system.get(), f, 0) < 0) return;
        av_frame_copy_props(system.get(), f);
        src = system.get();
    }
    if (!p) p = std::make_unique<Picture>();
    const int packed = packPicture(src, keepAlpha_, sws_, *p);
    packSeconds_ = nowSeconds() - t0;
    if (packed < 0) return;
    p->pts = std::max(0.0, pts);
    p->duration = dur;
    p->clock = clock;
    p->serial = serial;
    queuePicture(std::move(p), serial);
}

void Player::videoMain()
{
    FramePtr frame(av_frame_alloc());
    int serial = 0, errors = 0;
    double skip = -1, busy = 0;
    bool gotAny = false;
    bool sent = false, fresh = true;   // packets since the last flush; no picture since the decoder was opened
    int silent = 0;                    // packets in a row that gave no picture
    Item it;
    const auto receive = [&]()
    {
        for (;;)
        {
            const double t0 = nowSeconds();
            const int r = avcodec_receive_frame(vdec_.get(), frame.get());
            busy += nowSeconds() - t0;
            if (r < 0) return r;
            gotAny = true;
            fresh = false;
            silent = 0;
            errors = 0;
            packSeconds_ = 0;
            showDecoded(frame.get(), serial, skip);
            av_frame_unref(frame.get());
            busy += packSeconds_;   // not the wait for a place in the queue
            decodeMs_ = decodeMs_ * 0.9 + busy * 1000.0 * 0.1;
            busy = 0;
        }
    };
    const auto drain = [&](bool last)
    {
        avcodec_send_packet(vdec_.get(), nullptr);
        // MediaCodec works on its own threads and may answer "not yet" between the last pictures
        const double limit = nowSeconds() + 2;
        while (receive() == AVERROR(EAGAIN) && !abort_ && serial == serial_ && nowSeconds() < limit) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        avcodec_flush_buffers(vdec_.get());
        sent = false;
        if (!vShown_ && skipped_ && skipped_->width > 0)   // a seek past the last picture: show the last one
        {
            skip = -1;
            vNext_ = 0;
            showDecoded(skipped_.get(), serial, skip);
            av_frame_unref(skipped_.get());
        }
        if (last && late_ && late_->width > 0)   // the last picture stays on screen, however late it is
        {
            vNext_ = lateNext_;
            --dropped_;
            --decoded_;
            showDecoded(late_.get(), serial, skip);
        }
        if (late_) av_frame_unref(late_.get());
    };
    while (pop(vq_, it))
    {
        if (it.serial != serial_) continue;
        if (it.serial != serial)
        {
            serial = it.serial;
            if (sent)
            {
                // MediaCodec forgets the stream's headers when it is flushed before its first picture: open it again
                bool reopen;
                {
                    std::lock_guard<std::mutex> lock(infoMutex_);
                    reopen = fresh && hwUsed_ == "mediacodec";
                }
                if (!reopen || !openVideoDecoder(true)) avcodec_flush_buffers(vdec_.get());
            }
            sent = false;
            skip = skipUntil_;
            vOffset_ = 0;
            vNext_ = 0;
            vShown_ = false;
            if (skipped_) av_frame_unref(skipped_.get());
            if (late_) av_frame_unref(late_.get());
        }
        if (it.kind != Kind::Data)
        {
            drain(it.kind != Kind::Loop);
            if (it.kind == Kind::Loop) { vOffset_ = it.offset; vNext_ = 0; skip = -1; std::lock_guard<std::mutex> lock(picMutex_); if (serial == serial_) videoDone_ = false; }
            else { std::lock_guard<std::mutex> lock(picMutex_); if (serial == serial_) videoDone_ = true; }
            continue;
        }
        const double t0 = nowSeconds();
        int r = avcodec_send_packet(vdec_.get(), it.pkt.get());
        sent = true;
        busy += nowSeconds() - t0;
        if (r == AVERROR(EAGAIN))
        {
            receive();
            r = avcodec_send_packet(vdec_.get(), it.pkt.get());
        }
        int got = r < 0 ? r : receive();
        if (got == AVERROR_EOF || (got == AVERROR(EAGAIN) && ++silent < 100)) continue;
        // A damaged packet is skipped; a hardware decoder that cannot cope at all is replaced by the CPU
        ++errors;
        bool hardware;
        {
            std::lock_guard<std::mutex> lock(infoMutex_);
            hardware = !hwUsed_.empty();
        }
        if (hardware && (!gotAny || errors > 5 || silent >= 100))
        {
            silent = 0;
            if (!openVideoDecoder(false)) { failWith(Err::DecodeFailed, "The pictures could not be decoded: " + avText(got)); return; }
            errors = 0;
            const double p = position();
            std::lock_guard<std::mutex> lock(controlMutex_);
            if (!seekRequest_) seekRequest_ = Seek{ p, true };
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Audio thread
// ---------------------------------------------------------------------------------------------------------------------
bool Player::pushSound(std::vector<float>&& samples, double clock, double step, int serial)
{
    while (!abort_ && serial == serial_ && sound_->queuedSeconds() > kAudioAhead) std::this_thread::sleep_for(std::chrono::milliseconds(4));
    std::lock_guard<std::mutex> lock(picMutex_);   // the same lock a seek clears the sound under
    if (abort_ || serial != serial_) return false;
    sound_->push(std::move(samples), clock, step);
    return true;
}

bool Player::pushSilence(double from, double to, int serial)
{
    const double step = rate_ / kOutRate;
    while (to - from > step)
    {
        const double part = std::min(to - from, 0.1);
        const auto n = static_cast<std::size_t>(std::max(1.0, std::floor(part / step)));
        if (!pushSound(std::vector<float>(n * 2, 0.0f), from, step, serial)) return false;
        from += static_cast<double>(n) * step;
    }
    return true;
}

void Player::audioMain()
{
    FramePtr frame(av_frame_alloc()), out(av_frame_alloc());
    GraphPtr graph;
    AVFilterContext *src = nullptr, *sink = nullptr;
    int serial = 0, gFormat = -1, gRate = 0, gChannels = 0;
    double gTempo = 1, skip = -1, offset = 0;
    double inClock = 0, outClock = 0;         // clock of the next sample going in / coming out of the graph
    bool first = true;
    const AVRational tb = aTb_;

    const auto collect = [&]()
    {
        while (graph && av_buffersink_get_frame(sink, out.get()) >= 0)
        {
            const double step = gTempo / kOutRate;
            auto n = static_cast<std::size_t>(out->nb_samples);
            const auto* data = reinterpret_cast<const float*>(out->data[0]);
            double at = outClock;
            outClock += static_cast<double>(n) * step;
            if (skip >= 0)
            {
                const auto cut = static_cast<std::size_t>(std::clamp((skip - at) / step, 0.0, static_cast<double>(n)));
                data += cut * 2;
                n -= cut;
                at += static_cast<double>(cut) * step;
                if (n > 0) skip = -1;
            }
            if (n > 0)
            {
                auto v = sound_->recycled();
                v.assign(data, data + n * 2);
                pushSound(std::move(v), at, step, serial);
            }
            av_frame_unref(out.get());
        }
    };
    const auto closeGraph = [&]()
    {
        if (!graph) return;
        if (av_buffersrc_add_frame_flags(src, nullptr, 0) >= 0) collect();
        graph.reset();
    };
    const auto openGraph = [&](const AVFrame* f)
    {
        graph.reset(avfilter_graph_alloc());
        char layout[64] = {};
        av_channel_layout_describe(&f->ch_layout, layout, sizeof layout);
        char args[256];
        std::snprintf(args, sizeof args, "sample_rate=%d:sample_fmt=%s:channel_layout=%s:time_base=1/%d", f->sample_rate,
            av_get_sample_fmt_name(static_cast<AVSampleFormat>(f->format)), layout, f->sample_rate);
        gTempo = rate_;
        std::string chain;
        if (std::fabs(gTempo - 1.0) > 0.001)
        {
            double left = gTempo;
            while (left < 0.5) { chain += "atempo=0.5,"; left /= 0.5; }   // atempo's own minimum
            char t[40];
            std::snprintf(t, sizeof t, "atempo=%.5f,", left);
            chain += t;
        }
        else gTempo = 1.0;
        chain += "aformat=sample_fmts=flt:sample_rates=48000:channel_layouts=stereo";
        AVFilterInOut *ins = nullptr, *outs = nullptr;
        int r = avfilter_graph_create_filter(&src, avfilter_get_by_name("abuffer"), "in", args, nullptr, graph.get());
        if (r >= 0) r = avfilter_graph_create_filter(&sink, avfilter_get_by_name("abuffersink"), "out", nullptr, nullptr, graph.get());
        if (r >= 0)
        {
            outs = avfilter_inout_alloc();
            outs->name = av_strdup("in");
            outs->filter_ctx = src;
            ins = avfilter_inout_alloc();
            ins->name = av_strdup("out");
            ins->filter_ctx = sink;
            r = avfilter_graph_parse_ptr(graph.get(), chain.c_str(), &ins, &outs, nullptr);
            avfilter_inout_free(&ins);
            avfilter_inout_free(&outs);
        }
        if (r >= 0) r = avfilter_graph_config(graph.get(), nullptr);
        if (r < 0) { graph.reset(); return false; }
        gFormat = f->format;
        gRate = f->sample_rate;
        gChannels = f->ch_layout.nb_channels;
        outClock = inClock;
        return true;
    };
    const auto handle = [&](AVFrame* f)
    {
        if (f->ch_layout.order == AV_CHANNEL_ORDER_UNSPEC || f->ch_layout.nb_channels <= 0)
        {
            const int n = std::max(1, f->ch_layout.nb_channels);
            av_channel_layout_uninit(&f->ch_layout);
            av_channel_layout_default(&f->ch_layout, n);
        }
        double at = inClock;
        if (f->best_effort_timestamp != AV_NOPTS_VALUE) at = static_cast<double>(f->best_effort_timestamp) * av_q2d(tb) - mediaStart_ + offset;
        double gapFrom = inClock;
        if (first)
        {
            gapFrom = std::max(0.0, startClock_.load());   // the sound begins later than the pictures
            inClock = at;
            first = false;
        }
        if (at - gapFrom > 0.04)
        {
            closeGraph();
            if (skip < 0 || at > skip) pushSilence(std::max(gapFrom, skip), at, serial);
            inClock = at;
        }
        const double tempo = rate_;
        if (graph && (gFormat != f->format || gRate != f->sample_rate || gChannels != f->ch_layout.nb_channels
            || std::fabs((std::fabs(tempo - 1.0) > 0.001 ? tempo : 1.0) - gTempo) > 1e-6)) closeGraph();
        if (!graph && !openGraph(f)) return;
        inClock += static_cast<double>(f->nb_samples) / f->sample_rate;
        f->pts = AV_NOPTS_VALUE;
        if (av_buffersrc_add_frame_flags(src, f, 0) >= 0) collect();
    };
    const auto receive = [&]()
    {
        while (avcodec_receive_frame(adec_.get(), frame.get()) >= 0) { handle(frame.get()); av_frame_unref(frame.get()); }
    };
    Item it;
    while (pop(aq_, it))
    {
        if (it.serial != serial_) continue;
        if (it.serial != serial)
        {
            serial = it.serial;
            avcodec_flush_buffers(adec_.get());
            graph.reset();
            skip = skipUntil_;
            offset = inClock = outClock = 0;
            first = true;
        }
        if (it.kind == Kind::Data)
        {
            if (avcodec_send_packet(adec_.get(), it.pkt.get()) == AVERROR(EAGAIN)) { receive(); avcodec_send_packet(adec_.get(), it.pkt.get()); }
            receive();
            continue;
        }
        avcodec_send_packet(adec_.get(), nullptr);
        receive();
        avcodec_flush_buffers(adec_.get());
        closeGraph();
        if (it.kind == Kind::Loop)
        {
            // Silence up to the next round's start when the sound is shorter than the pictures
            if (it.offset - outClock > 0.005) pushSilence(std::max(outClock, skip), it.offset, serial);
            offset = inClock = outClock = it.offset;
            first = false;
            skip = -1;
        }
        std::lock_guard<std::mutex> lock(picMutex_);
        if (serial == serial_)
        {
            audioDone_ = it.kind == Kind::End;
            sound_->setFinished(audioDone_);
        }
    }
}

}  // namespace gmff
