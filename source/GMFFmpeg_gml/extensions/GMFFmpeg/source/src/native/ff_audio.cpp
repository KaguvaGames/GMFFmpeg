#include "ff_audio.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstring>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <combaseapi.h>
#endif

#include "ff_miniaudio.h"

namespace gmff {

static double steadyNow()
{
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// ---------------------------------------------------------------------------------------------------------------------
// AudioSource
// ---------------------------------------------------------------------------------------------------------------------
void AudioSource::push(std::vector<float>&& samples, double clock, double step)
{
    const auto n = static_cast<std::int64_t>(samples.size() / 2);
    if (n == 0) return;
    std::lock_guard<std::mutex> lock(m_);
    Chunk c;
    c.samples = std::move(samples);
    c.clock = clock;
    c.step = step;
    q_.push_back(std::move(c));
    frames_ += n;
    starved_ = false;
}

void AudioSource::clear()
{
    std::lock_guard<std::mutex> lock(m_);
    for (auto& c : q_)
        if (spare_.size() < 8) spare_.push_back(std::move(c.samples));
    q_.clear();
    frames_ = 0;
    finished_ = starved_ = valid_ = false;
}

void AudioSource::setPlaying(bool playing)
{
    std::lock_guard<std::mutex> lock(m_);
    playing_ = playing;
}

void AudioSource::setVolume(double v)
{
    std::lock_guard<std::mutex> lock(m_);
    volume_ = static_cast<float>(std::clamp(v, 0.0, 4.0));
}

void AudioSource::setFinished(bool finished)
{
    std::lock_guard<std::mutex> lock(m_);
    finished_ = finished;
}

double AudioSource::queuedSeconds() const
{
    std::lock_guard<std::mutex> lock(m_);
    return static_cast<double>(frames_) / kOutRate;
}

bool AudioSource::empty() const
{
    std::lock_guard<std::mutex> lock(m_);
    return q_.empty();
}

int AudioSource::underruns() const
{
    std::lock_guard<std::mutex> lock(m_);
    return underruns_;
}

bool AudioSource::front(double& clock) const
{
    std::lock_guard<std::mutex> lock(m_);
    if (q_.empty()) return false;
    clock = q_.front().clock + static_cast<double>(q_.front().pos) * q_.front().step;
    return true;
}

std::vector<float> AudioSource::recycled()
{
    std::lock_guard<std::mutex> lock(m_);
    if (spare_.empty()) return {};
    auto v = std::move(spare_.back());
    spare_.pop_back();
    v.clear();
    return v;
}

bool AudioSource::clock(double now, double& out) const
{
    std::lock_guard<std::mutex> lock(m_);
    if (!valid_) return false;
    // next_ will be heard ahead_ seconds after mixedAt_
    const double left = std::max(0.0, ahead_ - (now - mixedAt_));
    out = next_ - left * step_ * kOutRate;
    return true;
}

void AudioSource::mix(float* out, int frames, double now, double latency)
{
    std::lock_guard<std::mutex> lock(m_);
    const float target = playing_ ? volume_ : 0.0f;
    if (!playing_ && gain_ <= 0.0f) return;
    if (q_.empty())
    {
        if (playing_ && !finished_ && !starved_ && valid_) { ++underruns_; starved_ = true; }
        gain_ = 0;
        return;
    }
    // The volume moves over one block: no clicks on play, pause and volume changes
    const float from = gain_, slope = (target - from) / static_cast<float>(frames);
    int done = 0;
    while (done < frames && !q_.empty())
    {
        Chunk& c = q_.front();
        const std::size_t have = c.samples.size() / 2 - c.pos;
        const int n = static_cast<int>(std::min<std::size_t>(have, static_cast<std::size_t>(frames - done)));
        const float* s = c.samples.data() + c.pos * 2;
        for (int i = 0; i < n; ++i)
        {
            const float g = from + slope * static_cast<float>(done + i);
            out[(done + i) * 2] += s[i * 2] * g;
            out[(done + i) * 2 + 1] += s[i * 2 + 1] * g;
        }
        c.pos += static_cast<std::size_t>(n);
        done += n;
        frames_ -= n;
        next_ = c.clock + static_cast<double>(c.pos) * c.step;
        step_ = c.step;
        if (c.pos * 2 >= c.samples.size())
        {
            if (spare_.size() < 8) spare_.push_back(std::move(c.samples));
            q_.pop_front();
        }
    }
    gain_ = target;
    valid_ = true;
    mixedAt_ = now;
    ahead_ = latency + static_cast<double>(done) / kOutRate;
}

// ---------------------------------------------------------------------------------------------------------------------
// miniaudio says why a device fails only in its log
// ---------------------------------------------------------------------------------------------------------------------
namespace {
struct Log
{
    std::mutex m;
    std::string error;
    ma_log log{};
    Log()
    {
        ma_log_init(nullptr, &log);
        ma_log_register_callback(&log, ma_log_callback_init([](void* self, ma_uint32 level, const char* text)
        {
            if (level > MA_LOG_LEVEL_WARNING) return;
            auto* l = static_cast<Log*>(self);
            std::lock_guard<std::mutex> lock(l->m);
            l->error = text;
            while (!l->error.empty() && (l->error.back() == '\n' || l->error.back() == ' ')) l->error.pop_back();
        }, this));
    }
    std::string why(const char* what, ma_result r)
    {
        std::lock_guard<std::mutex> lock(m);
        std::string s = std::string(what) + ": " + ma_result_description(r);
        if (!error.empty()) s += " (" + error + ")";
        error.clear();
        return s;
    }
};
/// WASAPI is COM, and devices are opened and closed on worker threads that never initialised it: keep the process's
/// multithreaded apartment alive, which such threads then belong to
void keepCom()
{
#if defined(_WIN32)
    static const HRESULT once = [] { CO_MTA_USAGE_COOKIE cookie{}; return CoIncrementMTAUsage(&cookie); }();
    (void)once;
#endif
}

Log& logOf() { static auto* l = new Log; return *l; }
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// The device
// ---------------------------------------------------------------------------------------------------------------------
namespace {
struct Output
{
    std::mutex admin;                          // opening and closing
    std::mutex list;                           // sources, also taken by the device thread
    std::vector<std::shared_ptr<AudioSource>> sources;
    ma_context context{};
    ma_device device{};
    bool contextOpen = false, deviceOpen = false;
    double latency = 0.03;
};
Output& output() { static auto* o = new Output; return *o; }

void onPlayback(ma_device* dev, void* out, const void*, ma_uint32 frames)
{
    auto* o = static_cast<Output*>(dev->pUserData);
    auto* f = static_cast<float*>(out);
    const double now = steadyNow();
    std::lock_guard<std::mutex> lock(o->list);
    for (const auto& s : o->sources) s->mix(f, static_cast<int>(frames), now, o->latency);
}

bool openContext(Output& o, std::string& message)
{
    if (o.contextOpen) return true;
    keepCom();
    ma_context_config cc = ma_context_config_init();
    cc.threadPriority = ma_thread_priority_highest;
    cc.pLog = &logOf().log;
    // iOS: the audio session belongs to GameMaker
    cc.coreaudio.sessionCategory = ma_ios_session_category_none;
    cc.coreaudio.noAudioSessionActivate = MA_TRUE;
    cc.coreaudio.noAudioSessionDeactivate = MA_TRUE;
    const ma_result r = ma_context_init(nullptr, 0, &cc, &o.context);
    if (r != MA_SUCCESS) { message = logOf().why("No audio system", r); return false; }
    o.contextOpen = true;
    return true;
}
}  // namespace

bool audioAttach(const std::shared_ptr<AudioSource>& source, std::string& message)
{
    Output& o = output();
    std::lock_guard<std::mutex> admin(o.admin);
    if (!openContext(o, message)) return false;
    if (!o.deviceOpen)
    {
        ma_device_config dc = ma_device_config_init(ma_device_type_playback);
        dc.playback.format = ma_format_f32;
        dc.playback.channels = 2;
        dc.sampleRate = kOutRate;
        dc.periodSizeInMilliseconds = 10;
        dc.dataCallback = &onPlayback;
        dc.pUserData = &o;
        dc.noClip = MA_FALSE;
        ma_result r = ma_device_init(&o.context, &dc, &o.device);
        if (r == MA_SUCCESS)
        {
            const double rate = o.device.playback.internalSampleRate > 0 ? o.device.playback.internalSampleRate : kOutRate;
            o.latency = o.device.playback.internalPeriodSizeInFrames * std::max<ma_uint32>(1, o.device.playback.internalPeriods) / rate;
            o.latency = std::clamp(o.latency, 0.005, 0.25);
            r = ma_device_start(&o.device);
            if (r != MA_SUCCESS) ma_device_uninit(&o.device);
        }
        if (r != MA_SUCCESS) { message = logOf().why("No audio device", r); return false; }
        o.deviceOpen = true;
    }
    std::lock_guard<std::mutex> lock(o.list);
    o.sources.push_back(source);
    return true;
}

void audioDetach(const std::shared_ptr<AudioSource>& source)
{
    Output& o = output();
    std::lock_guard<std::mutex> admin(o.admin);
    bool last;
    {
        std::lock_guard<std::mutex> lock(o.list);
        o.sources.erase(std::remove(o.sources.begin(), o.sources.end(), source), o.sources.end());
        last = o.sources.empty();
    }
    if (last && o.deviceOpen) { ma_device_uninit(&o.device); o.deviceOpen = false; }
}

void audioShutdown()
{
    Output& o = output();
    std::lock_guard<std::mutex> admin(o.admin);
    if (o.deviceOpen) { ma_device_uninit(&o.device); o.deviceOpen = false; }
    {
        std::lock_guard<std::mutex> lock(o.list);
        o.sources.clear();
    }
    if (o.contextOpen) { ma_context_uninit(&o.context); o.contextOpen = false; }
}

// ---------------------------------------------------------------------------------------------------------------------
// Capture
// ---------------------------------------------------------------------------------------------------------------------
struct AudioCapture::Impl
{
    ma_context context{};
    ma_device device{};
    bool contextOpen = false, deviceOpen = false;
    Sink sink;
};

static void onCapture(ma_device* dev, void*, const void* in, ma_uint32 frames)
{
    const auto* sink = static_cast<AudioCapture::Sink*>(dev->pUserData);
    if (in && *sink) (*sink)(static_cast<const float*>(in), static_cast<int>(frames));
}

AudioCapture::AudioCapture() = default;
AudioCapture::~AudioCapture() { stop(); }

bool AudioCapture::start(bool microphone, int rate, int channels, Sink sink, std::string& message)
{
    stop();
    auto im = std::make_unique<Impl>();
    im->sink = std::move(sink);
#if !defined(_WIN32)
    if (!microphone) { message = "Recording the game's own sound needs Windows 10 2004 or later: use ffmpeg_recorder_mix_audio here"; return false; }
#endif
    keepCom();
    ma_context_config cc = ma_context_config_init();
    cc.coreaudio.sessionCategory = ma_ios_session_category_none;
    cc.pLog = &logOf().log;
    ma_result r = ma_context_init(nullptr, 0, &cc, &im->context);
    if (r != MA_SUCCESS) { message = logOf().why("No audio system", r); return false; }
    im->contextOpen = true;
    ma_device_config dc = ma_device_config_init(microphone ? ma_device_type_capture : ma_device_type_loopback);
    dc.capture.format = ma_format_f32;
    dc.capture.channels = static_cast<ma_uint32>(channels);
    dc.sampleRate = static_cast<ma_uint32>(rate);
    dc.periodSizeInMilliseconds = 10;
    dc.dataCallback = &onCapture;
    dc.pUserData = &im->sink;
#if defined(_WIN32)
    if (!microphone) dc.wasapi.loopbackProcessID = GetCurrentProcessId();
#endif
    r = ma_device_init(&im->context, &dc, &im->device);
    if (r == MA_SUCCESS)
    {
        im->deviceOpen = true;
        r = ma_device_start(&im->device);
    }
    impl_ = std::move(im);
    if (r != MA_SUCCESS)
    {
        message = logOf().why(microphone ? "The microphone could not start" : "Recording the game's sound could not start", r);
        stop();
        return false;
    }
    return true;
}

void AudioCapture::stop()
{
    if (!impl_) return;
    if (impl_->deviceOpen) ma_device_uninit(&impl_->device);
    if (impl_->contextOpen) ma_context_uninit(&impl_->context);
    impl_.reset();
}

}  // namespace gmff
