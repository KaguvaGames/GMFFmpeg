#include "ff_recorder.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>

namespace gmff {

static constexpr double kAudioLate = 0.25;                         // realtime: sound may still be mixed in this late
static constexpr std::size_t kGifHold = 256u * 1024u * 1024u;      // pictures kept for one common GIF palette

// ---------------------------------------------------------------------------------------------------------------------
// Life
// ---------------------------------------------------------------------------------------------------------------------
Recorder::Recorder(int id, RecorderConfig config, gm::wire::GMFunction callback)
    : id_(id), cfg_(std::move(config)), hasVideo_(cfg_.videoCodec != VCodec::None), gifFile_(cfg_.videoCodec == VCodec::GIF), callback_(std::move(callback))
{
    wanted_ = gifFile_ ? PixFmt::Rgba : cfg_.alpha ? PixFmt::PackedI420Alpha : PixFmt::PackedI420;
}

Recorder::~Recorder()
{
    finish();
    if (thread_.joinable()) thread_.join();
}

void Recorder::start() { thread_ = std::thread([this] { run(); }); }

void Recorder::finish()
{
    std::lock_guard<std::mutex> lock(m_);
    if (finishing_) return;
    endTime_ = mediaTimeLocked(nowSeconds());
    finishing_ = true;
    cv_.notify_all();
}

void Recorder::cancel()
{
    std::lock_guard<std::mutex> lock(m_);
    cancelled_ = finishing_ = true;
    cv_.notify_all();
}

bool Recorder::isCancelled()
{
    std::lock_guard<std::mutex> lock(m_);
    return cancelled_;
}

void Recorder::silence()
{
    silent_ = true;
    std::lock_guard<std::mutex> lock(callbackMutex_);
    callback_ = nullptr;
}

void Recorder::send(Event type, Err error, const std::string& message)
{
    gm_structs::FFmpegRecorderEvent e{};
    e.recorder = id_;
    e.type = type;
    e.error = static_cast<std::int32_t>(error);
    e.message = message;
    e.path = cfg_.path;
    e.video_encoder = videoName_;
    e.audio_encoder = audioName_;
    e.hardware = hardware_;
    e.frames = encoded_;
    if (type == Event::Finished)
    {
        std::lock_guard<std::mutex> lock(m_);
        e.duration = std::max(static_cast<double>(lastIndex_ + 1) / cfg_.fps, aenc_ ? static_cast<double>(audioPts_) / cfg_.sampleRate : 0.0);
        e.bytes = bytes_;
    }
    std::lock_guard<std::mutex> lock(callbackMutex_);
    if (callback_ && !silent_) callback_.call(e);
}

double Recorder::mediaTimeLocked(double now)
{
    if (!cfg_.realtime) return hasVideo_ ? static_cast<double>(lastIndex_ + 1) / cfg_.fps : 0.0;
    if (finishing_) return endTime_;
    if (!opened_) return 0;
    return (paused_ ? pausedAt_ : now) - startTime_;
}

double Recorder::mediaTime()
{
    std::lock_guard<std::mutex> lock(m_);
    return mediaTimeLocked(nowSeconds());
}

void Recorder::setPaused(bool paused)
{
    std::lock_guard<std::mutex> lock(m_);
    if (paused == paused_) return;
    const double now = nowSeconds();
    if (paused) pausedAt_ = now;
    else if (opened_) startTime_ += now - pausedAt_;
    paused_ = paused;
}

gm_structs::FFmpegRecorderStats Recorder::stats()
{
    gm_structs::FFmpegRecorderStats s{};
    std::lock_guard<std::mutex> lock(m_);
    s.time = mediaTimeLocked(nowSeconds());
    s.frames = encoded_;
    s.frames_queued = static_cast<std::int32_t>(queue_.size());
    s.frames_dropped = dropped_;
    s.bytes = bytes_;
    s.encode_ms = encodeMs_;
    return s;
}

// ---------------------------------------------------------------------------------------------------------------------
// Pictures coming in
// ---------------------------------------------------------------------------------------------------------------------
bool Recorder::frameDue()
{
    if (!hasVideo_ || failed_) return false;
    std::lock_guard<std::mutex> lock(m_);
    if (finishing_ || paused_) return false;
    if (!cfg_.realtime) return static_cast<int>(queue_.size()) < cfg_.queue;
    // From a quarter of a picture's time after the last one on: a game at the same rate never misses its turn by a hair
    return opened_ && mediaTimeLocked(nowSeconds()) * cfg_.fps > static_cast<double>(lastIndex_) + 0.25;
}

int Recorder::addFrame(const std::uint8_t* data, std::size_t bytes, PixFmt format)
{
    if (!hasVideo_) return fail(Err::NoVideo, "This recorder has no pictures (started with 0 x 0 or a sound file)");
    if (failed_) return fail(Err::EncodeFailed, "The recording stopped after an error");
    if (gifFile_ && format != PixFmt::Rgba) return fail(Err::InvalidArgument, "GIF recordings take Rgba pictures");
    const auto w = static_cast<std::size_t>(cfg_.width), h = static_cast<std::size_t>(cfg_.height);
    const std::size_t half = (h + 1) / 2, stride = (w + 7) & ~static_cast<std::size_t>(7);
    std::size_t need = 0;
    switch (format)
    {
        case PixFmt::Rgba: need = w * 4 * h; break;
        case PixFmt::PackedI420:
        case PixFmt::PackedNv12: need = stride * (h + half); break;
        case PixFmt::PackedI420Alpha: need = stride * (h * 2 + half); break;
        default: return fail(Err::InvalidArgument, "Unknown pixel format");
    }
    if (bytes < need) return fail(Err::BufferTooSmall, "A picture needs " + std::to_string(need) + " bytes");

    Frame f;
    {
        std::lock_guard<std::mutex> lock(m_);
        if (finishing_) return fail(Err::InvalidHandle, "The recorder is finishing");
        if (paused_) return 0;
        std::int64_t index = lastIndex_ + 1;
        if (cfg_.realtime)
        {
            if (!opened_) return fail(Err::NotReady, "The recorder is still starting (wait for Started)");
            const double at = mediaTimeLocked(nowSeconds()) * cfg_.fps;
            if (at <= static_cast<double>(lastIndex_) + 0.25) return 0;    // too early: not needed
            if (at >= static_cast<double>(index) + 0.75) index = std::max(index, static_cast<std::int64_t>(std::floor(at + 0.25)));
        }
        if (static_cast<int>(queue_.size()) >= cfg_.queue)
        {
            if (cfg_.realtime) { ++dropped_; lastIndex_ = index; }
            return fail(Err::Busy, "The encoder is behind");
        }
        lastIndex_ = index;
        f.index = index;
        if (!spare_.empty()) { f.data = std::move(spare_.back()); spare_.pop_back(); }
    }
    f.format = format;
    f.data.assign(data, data + need);
    std::lock_guard<std::mutex> lock(m_);
    queue_.push_back(std::move(f));
    cv_.notify_one();
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Sound coming in
// ---------------------------------------------------------------------------------------------------------------------
void Recorder::mixIn(const float* s, std::int64_t frames, std::int64_t at, float gain)
{
    if (at < mixBase_)   // that part is already in the file
    {
        const std::int64_t cut = std::min(frames, mixBase_ - at);
        s += cut * cfg_.channels;
        frames -= cut;
        at += cut;
    }
    if (frames <= 0) return;
    const auto from = static_cast<std::size_t>((at - mixBase_) * cfg_.channels), n = static_cast<std::size_t>(frames * cfg_.channels);
    if (mix_.size() < from + n) mix_.resize(from + n, 0.0f);
    for (std::size_t i = 0; i < n; ++i) mix_[from + i] += s[i] * gain;
    mixEnd_ = std::max(mixEnd_, at + frames);
}

static std::vector<float> convert(SwrContext* s, const std::uint8_t* data, int frames, int outChannels, bool flush)
{
    std::vector<float> out;
    const auto ch = static_cast<std::size_t>(outChannels);
    std::size_t have = 0;
    const auto pull = [&](const std::uint8_t** in, int n)
    {
        const int room = swr_get_out_samples(s, n);
        if (room <= 0) return 0;
        out.resize((have + static_cast<std::size_t>(room)) * ch);
        auto* dst = reinterpret_cast<std::uint8_t*>(out.data() + have * ch);
        const int got = swr_convert(s, &dst, room, in, n);
        if (got > 0) have += static_cast<std::size_t>(got);
        return got;
    };
    pull(&data, frames);
    for (int i = 0; flush && i < 16 && pull(nullptr, 0) > 0; ++i) {}
    out.resize(have * ch);
    return out;
}

static AVSampleFormat formatOf(gm_enums::FFmpegSampleFormat f) { return f == gm_enums::FFmpegSampleFormat::S16 ? AV_SAMPLE_FMT_S16 : AV_SAMPLE_FMT_FLT; }

// What every piece of sound has to pass. 0 with frames == 0: nothing to do
int Recorder::acceptSound(int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels, int& frames, double& now)
{
    frames = 0;
    if (cfg_.audioCodec == ACodec::None) return fail(Err::NoAudio, "The recorder was started without sound: set audio: true in the options");
    if (format != gm_enums::FFmpegSampleFormat::S16 && format != gm_enums::FFmpegSampleFormat::F32) return fail(Err::InvalidArgument, "Unknown sample format");
    if (rate < 1000 || rate > 384000 || channels < 1 || channels > 8 || bytes < 0) return fail(Err::InvalidArgument, "Bad sample rate, channels or size");
    if (failed_) return fail(Err::EncodeFailed, "The recording stopped after an error");
    std::lock_guard<std::mutex> lock(m_);
    if (finishing_) return fail(Err::InvalidHandle, "The recorder is finishing");
    if (cfg_.realtime && !opened_) return fail(Err::NotReady, "The recorder is still starting (wait for Started)");
    if (paused_) return 0;
    now = mediaTimeLocked(nowSeconds());
    frames = bytes / ((format == gm_enums::FFmpegSampleFormat::S16 ? 2 : 4) * channels);
    return 0;
}

int Recorder::addAudio(const std::uint8_t* data, int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels)
{
    int frames = 0;
    double now = 0;
    if (const int r = acceptSound(bytes, format, rate, channels, frames, now); r < 0 || frames == 0) return r;
    std::lock_guard<std::mutex> lock(audioMutex_);
    if (!streamSwr_ || rate != streamRate_ || channels != streamChannels_ || static_cast<int>(format) != streamFormat_)
    {
        streamSwr_ = makeSwr(rate, channels, formatOf(format), cfg_.sampleRate, cfg_.channels, AV_SAMPLE_FMT_FLT);
        if (!streamSwr_) return fail(Err::InvalidArgument, "That sound layout cannot be converted");
        streamRate_ = rate;
        streamChannels_ = channels;
        streamFormat_ = static_cast<int>(format);
    }
    const auto v = convert(streamSwr_.get(), data, frames, cfg_.channels, false);
    const auto n = static_cast<std::int64_t>(v.size()) / cfg_.channels;
    const auto here = static_cast<std::int64_t>(now * cfg_.sampleRate);
    if (streamPos_ < 0) streamPos_ = cfg_.realtime ? here : mixBase_;
    if (cfg_.realtime && streamPos_ < mixBase_) streamPos_ = here;   // the stream stopped for a while: go on from now
    mixIn(v.data(), n, streamPos_, 1.0f);
    streamPos_ += n;
    return 0;
}

int Recorder::mixAudio(const std::uint8_t* data, int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels, double gain, double delay)
{
    if (!(delay >= 0 && delay <= 3600) || !(gain >= 0 && gain <= 100)) return fail(Err::InvalidArgument, "Bad gain or delay");
    int frames = 0;
    double now = 0;
    if (const int r = acceptSound(bytes, format, rate, channels, frames, now); r < 0 || frames == 0) return r;
    const SwrPtr s = makeSwr(rate, channels, formatOf(format), cfg_.sampleRate, cfg_.channels, AV_SAMPLE_FMT_FLT);
    if (!s) return fail(Err::InvalidArgument, "That sound layout cannot be converted");
    const auto v = convert(s.get(), data, frames, cfg_.channels, true);
    std::lock_guard<std::mutex> lock(audioMutex_);
    mixIn(v.data(), static_cast<std::int64_t>(v.size()) / cfg_.channels, std::llround((now + delay) * cfg_.sampleRate), static_cast<float>(gain));
    return 0;
}

void Recorder::capture(const float* samples, int frames)
{
    double now = -1;
    {
        std::lock_guard<std::mutex> lock(m_);
        if (opened_ && !finishing_ && !paused_) now = mediaTimeLocked(nowSeconds());
    }
    std::lock_guard<std::mutex> lock(audioMutex_);
    if (now < 0) { capturePos_ = -1; return; }
    const auto at = static_cast<std::int64_t>(now * cfg_.sampleRate) - frames;
    // Blocks arrive unevenly: they are joined without gaps unless they drift too far from the clock
    if (capturePos_ < 0 || std::llabs(capturePos_ - at) > cfg_.sampleRate * 15 / 100) capturePos_ = std::max<std::int64_t>(0, at);
    mixIn(samples, frames, capturePos_, 1.0f);
    capturePos_ += frames;
}

// How far the sound is complete, in samples
std::int64_t Recorder::audioLimit(bool last)
{
    const double t = mediaTime();
    const auto at = static_cast<std::int64_t>(std::llround(t * cfg_.sampleRate));
    if (cfg_.realtime) return last ? at : static_cast<std::int64_t>((t - kAudioLate) * cfg_.sampleRate);
    std::lock_guard<std::mutex> lock(audioMutex_);
    if (last) return hasVideo_ ? at : mixEnd_;
    if (!hasVideo_) return streamPos_;
    // Rendering: the stream may come before or after its pictures; until there is one, wait ten seconds for it
    return streamPos_ >= 0 ? std::min(at, streamPos_) : at - std::int64_t(10) * cfg_.sampleRate;
}

// ---------------------------------------------------------------------------------------------------------------------
// Worker: opening
// ---------------------------------------------------------------------------------------------------------------------
Err Recorder::openVideo(std::string& message)
{
    vst_ = avformat_new_stream(fmt_, nullptr);
    if (!vst_) { message = "Out of memory"; return Err::EncodeFailed; }
    const bool global = (fmt_->oformat->flags & AVFMT_GLOBALHEADER) != 0;
    VCodec used = cfg_.videoCodec;
    if (gifFile_)
    {
        const AVCodec* enc = avcodec_find_encoder_by_name("gif");
        venc_.reset(avcodec_alloc_context3(enc));
        venc_->width = cfg_.width;
        venc_->height = cfg_.height;
        venc_->pix_fmt = AV_PIX_FMT_PAL8;
        venc_->time_base = { 1, 100 };
        venc_->framerate = rateOf(cfg_.fps);
        const int r = avcodec_open2(venc_.get(), enc, nullptr);
        if (r < 0) { message = "The GIF encoder did not open: " + avText(r); return Err::EncoderUnavailable; }
        videoName_ = "gif";
    }
    else
    {
        std::vector<VCodec> codecs = { used };
        if (used == VCodec::Auto) codecs = { VCodec::H264, VCodec::MPEG4 };
        int err = 0;
        for (const VCodec codec : codecs)
        {
            for (const auto& c : candidates(codec, cfg_.hardware, cfg_.realtime, cfg_.alpha))
            {
                // The GPU's encoders may open and then not work: they are tried first
                if (c.hardware && !encoderWorks(c, codec)) { err = AVERROR_EXTERNAL; continue; }
                venc_ = openCandidate(c, cfg_, codec, global, err);
                if (!venc_) continue;
                hardware_ = c.hardware;
                videoName_ = c.name;
                used = codec;
                break;
            }
            if (venc_) break;
        }
        if (!venc_)
        {
            message = std::string("No ") + (cfg_.hardware == Hw::Only ? "hardware " : "") + "encoder for " + avcodec_get_name(codecIdOf(codecs.front())) + " on this machine";
            if (err < 0 && err != AVERROR_ENCODER_NOT_FOUND && err != AVERROR_EXTERNAL) message += " (" + avText(err) + ")";
            return Err::EncoderUnavailable;
        }
        picture_.reset(av_frame_alloc());
        picture_->format = venc_->pix_fmt;
        picture_->width = cfg_.width;
        picture_->height = cfg_.height;
        picture_->color_range = venc_->color_range;
        picture_->colorspace = venc_->colorspace;
        picture_->color_primaries = venc_->color_primaries;
        picture_->color_trc = venc_->color_trc;
        picture_->chroma_location = venc_->chroma_sample_location;
        if (av_frame_get_buffer(picture_.get(), 0) < 0) { message = "Out of memory"; return Err::EncodeFailed; }
    }
    avcodec_parameters_from_context(vst_->codecpar, venc_.get());
    vst_->codecpar->codec_tag = 0;
    const std::string mux = fmt_->oformat->name;
    if (used == VCodec::HEVC && (mux == "mp4" || mux == "mov")) vst_->codecpar->codec_tag = MKTAG('h', 'v', 'c', '1');   // Apple's players want it
    vst_->time_base = venc_->time_base;
    vst_->avg_frame_rate = vst_->r_frame_rate = venc_->framerate;
    if (cfg_.alpha && !gifFile_) av_dict_set(&vst_->metadata, "alpha_mode", "1", 0);
    return Err::Ok;
}

Err Recorder::openAudio(std::string& message)
{
    const AVCodec* enc = avcodec_find_encoder_by_name(audioEncoderName(cfg_.audioCodec));
    if (!enc) { message = "No encoder for the sound"; return Err::EncoderUnavailable; }
    ast_ = avformat_new_stream(fmt_, nullptr);
    aenc_.reset(avcodec_alloc_context3(enc));
    if (!ast_ || !aenc_) { message = "Out of memory"; return Err::EncodeFailed; }
    AVSampleFormat sf = AV_SAMPLE_FMT_FLTP;
    const void* list = nullptr;
    int n = 0;
    if (avcodec_get_supported_config(nullptr, enc, AV_CODEC_CONFIG_SAMPLE_FORMAT, 0, &list, &n) >= 0 && list && n > 0)
        sf = static_cast<const AVSampleFormat*>(list)[0];
    aenc_->sample_fmt = sf;
    aenc_->sample_rate = cfg_.sampleRate;
    aenc_->time_base = { 1, cfg_.sampleRate };
    av_channel_layout_default(&aenc_->ch_layout, cfg_.channels);
    aenc_->bit_rate = cfg_.audioBitrate > 0 ? cfg_.audioBitrate : (cfg_.audioCodec == ACodec::Opus ? 64000 : 80000) * std::int64_t(cfg_.channels);
    if (fmt_->oformat->flags & AVFMT_GLOBALHEADER) aenc_->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
    const int r = avcodec_open2(aenc_.get(), enc, nullptr);
    if (r < 0) { message = "The sound encoder did not open: " + avText(r); return Err::EncoderUnavailable; }
    encSwr_ = makeSwr(cfg_.sampleRate, cfg_.channels, AV_SAMPLE_FMT_FLT, cfg_.sampleRate, cfg_.channels, sf);
    if (!encSwr_) { message = "The sound cannot be converted for the encoder"; return Err::EncoderUnavailable; }
    avcodec_parameters_from_context(ast_->codecpar, aenc_.get());
    ast_->time_base = aenc_->time_base;
    sound_.reset(av_frame_alloc());
    audioName_ = enc->name;
    return Err::Ok;
}

Err Recorder::open(std::string& message)
{
    packet_.reset(av_packet_alloc());
    // "file:" keeps FFmpeg from reading a protocol into the name
    int r = avformat_alloc_output_context2(&fmt_, nullptr, muxerForPath(cfg_.path), ("file:" + cfg_.path).c_str());
    if (r < 0 || !fmt_) { message = "No writer for this file type"; return Err::UnsupportedFormat; }
    if (hasVideo_)
        if (const Err e = openVideo(message); e != Err::Ok) return e;
    if (cfg_.audioCodec != ACodec::None)
        if (const Err e = openAudio(message); e != Err::Ok) return e;
    if (!cfg_.title.empty()) av_dict_set(&fmt_->metadata, "title", cfg_.title.c_str(), 0);
    fmt_->max_interleave_delta = 0;   // rendering may add all its sound after its pictures
    r = avio_open2(&fmt_->pb, fmt_->url, AVIO_FLAG_WRITE, nullptr, nullptr);
    if (r < 0) { message = "Could not create " + cfg_.path + ": " + avText(r); return Err::OpenFailed; }
    AVDictionary* opts = nullptr;
    const std::string mux = fmt_->oformat->name;
    if (mux == "mp4" || mux == "mov" || mux == "ipod") av_dict_set(&opts, "movflags", "+faststart", 0);
    r = avformat_write_header(fmt_, &opts);
    av_dict_free(&opts);
    if (r < 0) { message = "Could not start the file: " + avText(r); return Err::WriteFailed; }
    headerWritten_ = true;
    return Err::Ok;
}

// ---------------------------------------------------------------------------------------------------------------------
// Worker: encoding
// ---------------------------------------------------------------------------------------------------------------------
int Recorder::writePackets(AVCodecContext* enc, AVStream* st)
{
    for (;;)
    {
        int r = avcodec_receive_packet(enc, packet_.get());
        if (r == AVERROR(EAGAIN) || r == AVERROR_EOF) return 0;
        if (r < 0) return r;
        packet_->stream_index = st->index;
        if (st == vst_) ++videoPackets_;
        if (packet_->duration <= 0 && enc->codec_type == AVMEDIA_TYPE_VIDEO)
            packet_->duration = std::max<std::int64_t>(1, av_rescale_q(1, av_inv_q(enc->framerate), enc->time_base));
        av_packet_rescale_ts(packet_.get(), enc->time_base, st->time_base);
        r = av_interleaved_write_frame(fmt_, packet_.get());
        if (r >= 0 && fmt_->pb->error < 0) r = fmt_->pb->error;
        if (r < 0) { writeError_ = r; return r; }
        bytes_ = static_cast<double>(std::max<std::int64_t>(0, avio_tell(fmt_->pb)));
    }
}

int Recorder::encodePicture(const AVFrame* picture)
{
    int r = avcodec_send_frame(venc_.get(), picture);
    if (r == AVERROR(EAGAIN))
    {
        r = writePackets(venc_.get(), vst_);
        if (r < 0) return r;
        r = avcodec_send_frame(venc_.get(), picture);
    }
    if (r < 0 && r != AVERROR_EOF) return r;
    return writePackets(venc_.get(), vst_);
}

int Recorder::encodeFrame(Frame& f)
{
    if (gifFile_)
    {
        if (cfg_.gifLocal || gif_) return gifPush(f);
        gifHeldBytes_ += f.data.size();
        gifHeld_.push_back(std::move(f));
        if (gifHeldBytes_ < kGifHold) return 0;
        int r = gifGraph(true);   // too much to hold: a palette per picture instead
        for (; r >= 0 && !gifHeld_.empty(); gifHeld_.pop_front()) r = gifPush(gifHeld_.front());
        return r;
    }
    int r = av_frame_make_writable(picture_.get());
    if (r < 0) return r;
    AVFrame in{};
    viewPacked(&in, f.format, cfg_.width, cfg_.height, f.data.data());
    const auto from = static_cast<AVPixelFormat>(in.format), to = venc_->pix_fmt;
    if (from == to)
        av_image_copy2(picture_->data, picture_->linesize, in.data, in.linesize, to, cfg_.width, cfg_.height);
    else
    {
        const bool fullOut = venc_->color_range == AVCOL_RANGE_JPEG;
        SwsContext* s = sws_getCachedContext(sws_.release(), cfg_.width, cfg_.height, from, cfg_.width, cfg_.height, to == AV_PIX_FMT_YUVJ420P ? AV_PIX_FMT_YUV420P : to,
            SWS_BILINEAR | SWS_ACCURATE_RND, nullptr, nullptr, nullptr);
        sws_.reset(s);
        if (!s) return AVERROR(EINVAL);
        const int* bt709 = sws_getCoefficients(SWS_CS_ITU709);
        sws_setColorspaceDetails(s, bt709, f.format == PixFmt::Rgba, bt709, fullOut, 0, 1 << 16, 1 << 16);
        r = sws_scale(s, in.data, in.linesize, 0, cfg_.height, picture_->data, picture_->linesize);
        if (r < 0) return r;
    }
    picture_->pts = f.index;
    picture_->duration = 1;
    picture_->pict_type = AV_PICTURE_TYPE_NONE;
    return encodePicture(picture_.get());
}

int Recorder::gifGraph(bool local)
{
    gif_.reset(avfilter_graph_alloc());
    gif_->nb_threads = 1;
    const AVRational fr = rateOf(cfg_.fps);
    const std::string args = "video_size=" + std::to_string(cfg_.width) + "x" + std::to_string(cfg_.height) + ":pix_fmt=" + (cfg_.alpha ? "rgba" : "rgb0")
        + ":time_base=" + std::to_string(fr.den) + "/" + std::to_string(fr.num) + ":pixel_aspect=1/1";
    const std::string chain = std::string("format=bgra,split[a][b];[a]palettegen=reserve_transparent=") + (cfg_.alpha ? "1" : "0")
        + (local ? ":stats_mode=single" : ":stats_mode=diff") + "[p];[b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" + (local ? ":new=1" : "");
    int r = avfilter_graph_create_filter(&gifIn_, avfilter_get_by_name("buffer"), "in", args.c_str(), nullptr, gif_.get());
    if (r >= 0) r = avfilter_graph_create_filter(&gifOut_, avfilter_get_by_name("buffersink"), "out", nullptr, nullptr, gif_.get());
    if (r < 0) return r;
    AVFilterInOut *outs = avfilter_inout_alloc(), *ins = avfilter_inout_alloc();
    outs->name = av_strdup("in");
    outs->filter_ctx = gifIn_;
    ins->name = av_strdup("out");
    ins->filter_ctx = gifOut_;
    r = avfilter_graph_parse_ptr(gif_.get(), chain.c_str(), &ins, &outs, nullptr);
    avfilter_inout_free(&ins);
    avfilter_inout_free(&outs);
    if (r >= 0) r = avfilter_graph_config(gif_.get(), nullptr);
    return r;
}

int Recorder::gifPush(const Frame& f)
{
    if (!gif_)
        if (const int r = gifGraph(true); r < 0) return r;
    AVFrame in{};
    viewPacked(&in, PixFmt::Rgba, cfg_.width, cfg_.height, f.data.data());
    const FramePtr copy(av_frame_alloc());
    copy->format = cfg_.alpha ? AV_PIX_FMT_RGBA : AV_PIX_FMT_RGB0;   // without transparency the surface's alpha does not count
    copy->width = cfg_.width;
    copy->height = cfg_.height;
    int r = av_frame_get_buffer(copy.get(), 0);
    if (r < 0) return r;
    av_image_copy2(copy->data, copy->linesize, in.data, in.linesize, AV_PIX_FMT_RGBA, cfg_.width, cfg_.height);
    copy->pts = f.index;
    copy->duration = 1;
    copy->sample_aspect_ratio = { 1, 1 };
    r = av_buffersrc_add_frame_flags(gifIn_, copy.get(), AV_BUFFERSRC_FLAG_PUSH);
    return r < 0 ? r : gifPull();
}

int Recorder::gifPull()
{
    const FramePtr out(av_frame_alloc());
    for (;;)
    {
        int r = av_buffersink_get_frame(gifOut_, out.get());
        if (r == AVERROR(EAGAIN) || r == AVERROR_EOF) return 0;
        if (r < 0) return r;
        out->pts = av_rescale_q(out->pts, av_buffersink_get_time_base(gifOut_), venc_->time_base);
        out->duration = 0;
        out->pict_type = AV_PICTURE_TYPE_NONE;
        r = encodePicture(out.get());
        av_frame_unref(out.get());
        if (r < 0) return r;
    }
}

int Recorder::encodeAudio(std::int64_t until, bool last)
{
    if (!aenc_) return 0;
    const int size = aenc_->frame_size > 0 ? aenc_->frame_size : 1024;
    const auto ch = static_cast<std::size_t>(cfg_.channels);
    std::vector<float> block(static_cast<std::size_t>(size) * ch);
    while (until - audioPts_ >= size || (last && until > audioPts_))
    {
        int n = static_cast<int>(std::min<std::int64_t>(size, until - audioPts_));
        std::fill(block.begin(), block.end(), 0.0f);
        {
            std::lock_guard<std::mutex> lock(audioMutex_);
            const std::size_t have = std::min(static_cast<std::size_t>(n) * ch, mix_.size());
            for (std::size_t i = 0; i < have; ++i) block[i] = std::clamp(mix_[i], -1.0f, 1.0f);
            mix_.erase(mix_.begin(), mix_.begin() + static_cast<std::ptrdiff_t>(have));
            mixBase_ += n;
        }
        const std::int64_t pts = audioPts_;
        audioPts_ += n;
        if (n < size && !(aenc_->codec->capabilities & (AV_CODEC_CAP_SMALL_LAST_FRAME | AV_CODEC_CAP_VARIABLE_FRAME_SIZE))) n = size;
        av_frame_unref(sound_.get());
        sound_->format = aenc_->sample_fmt;
        sound_->sample_rate = cfg_.sampleRate;
        sound_->nb_samples = n;
        av_channel_layout_copy(&sound_->ch_layout, &aenc_->ch_layout);
        int r = av_frame_get_buffer(sound_.get(), 0);
        if (r < 0) return r;
        const auto* in = reinterpret_cast<const std::uint8_t*>(block.data());
        r = swr_convert(encSwr_.get(), sound_->extended_data, n, &in, n);
        if (r < 0) return r;
        sound_->pts = pts;
        r = avcodec_send_frame(aenc_.get(), sound_.get());
        if (r >= 0) r = writePackets(aenc_.get(), ast_);
        if (r < 0) return r;
    }
    return 0;
}

int Recorder::flushAll()
{
    int r = encodeAudio(audioLimit(true), true);
    if (r >= 0 && gifFile_)
    {
        if (!gif_) r = gifGraph(false);
        for (; r >= 0 && !gifHeld_.empty(); gifHeld_.pop_front()) r = gifPush(gifHeld_.front());
        if (r >= 0) r = av_buffersrc_add_frame_flags(gifIn_, nullptr, AV_BUFFERSRC_FLAG_PUSH);
        if (r >= 0) r = gifPull();
    }
    if (r >= 0 && venc_) r = encodePicture(nullptr);
    if (r >= 0 && venc_ && videoPackets_ == 0) r = AVERROR_EXTERNAL;   // an encoder that took the pictures and gave nothing
    if (r >= 0 && aenc_) r = avcodec_send_frame(aenc_.get(), nullptr);
    if (r >= 0 && aenc_) r = writePackets(aenc_.get(), ast_);
    return r;
}

void Recorder::run()
{
    std::string message;
    Err e = open(message);
    if (e == Err::Ok)
    {
        {
            std::lock_guard<std::mutex> lock(m_);
            startTime_ = nowSeconds();
            if (paused_) pausedAt_ = startTime_;
            opened_ = true;
        }
        std::string why;
        const bool silentCapture = cfg_.capture != gm_enums::FFmpegAudioCapture::None && aenc_
            && !capture_.start(cfg_.capture == gm_enums::FFmpegAudioCapture::Microphone, cfg_.sampleRate, cfg_.channels, [this](const float* s, int n) { capture(s, n); }, why);
        if (silentCapture) send(Event::Started, Err::AudioDeviceFailed, "Recording without the captured sound: " + why);
        else send(Event::Started);

        int r = 0;
        bool done = false;
        while (r >= 0 && !done)
        {
            Frame f;
            bool got = false;
            {
                std::unique_lock<std::mutex> lock(m_);
                cv_.wait_for(lock, std::chrono::milliseconds(aenc_ ? 20 : 200), [this] { return !queue_.empty() || finishing_; });
                if (cancelled_) break;
                if (!queue_.empty()) { f = std::move(queue_.front()); queue_.pop_front(); got = true; }
                else done = finishing_;
            }
            if (got)
            {
                const double t0 = nowSeconds();
                r = encodeFrame(f);
                ++encoded_;
                const double ms = (nowSeconds() - t0) * 1000.0;
                encodeMs_ = encoded_ == 1 ? ms : encodeMs_ * 0.9 + ms * 0.1;
                std::lock_guard<std::mutex> lock(m_);
                if (!f.data.empty() && spare_.size() < 4) spare_.push_back(std::move(f.data));
            }
            if (r >= 0 && !done) r = encodeAudio(audioLimit(false), false);
        }
        capture_.stop();
        if (isCancelled()) e = Err::Cancelled;
        else if (r >= 0 && venc_ && encoded_ == 0) { e = Err::InvalidArgument; message = "No pictures were added"; }
        else
        {
            if (r >= 0) r = flushAll();
            if (r < 0)
            {
                e = writeError_ < 0 ? Err::WriteFailed : Err::EncodeFailed;
                message = (writeError_ < 0 ? "Writing failed: " : "Encoding failed: ") + avText(r);
            }
        }
    }
    else if (isCancelled()) e = Err::Cancelled;

    const bool created = fmt_ && fmt_->pb;
    if (headerWritten_)
    {
        const int r = av_write_trailer(fmt_);
        if (r < 0 && e == Err::Ok) { e = Err::WriteFailed; message = "Could not complete the file: " + avText(r); }
    }
    if (created)
    {
        const int r = avio_closep(&fmt_->pb);
        if (r < 0 && e == Err::Ok) { e = Err::WriteFailed; message = "Could not complete the file: " + avText(r); }
    }
    if (fmt_) avformat_free_context(fmt_);
    fmt_ = nullptr;
    std::error_code ec;
    const auto file = std::filesystem::u8path(cfg_.path);
    // What an error left behind is kept (it may play up to there), unless there is nothing in it
    if (created && (e == Err::Cancelled || (e != Err::Ok && encoded_ == 0))) std::filesystem::remove(file, ec);
    if (e == Err::Ok)
    {
        const auto n = std::filesystem::file_size(file, ec);
        if (!ec) bytes_ = static_cast<double>(n);
        send(Event::Finished);
    }
    else if (e == Err::Cancelled) send(Event::Cancelled);
    else
    {
        fail(e, message);
        failed_ = true;
        send(Event::Error, e, message);
    }
    over_ = true;
}

}  // namespace gmff
