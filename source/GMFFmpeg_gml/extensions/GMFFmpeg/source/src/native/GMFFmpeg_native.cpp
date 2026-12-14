// The functions GameMaker calls (declared by extgen from spec.gmidl): argument checks and handles.
#include "ff_files.h"
#include "ff_player.h"
#include "ff_recorder.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <map>

#if defined(__ANDROID__)
extern "C" {
#include <libavcodec/jni.h>
}
#include <android/log.h>
#include <jni.h>
#endif

using namespace gmff;

// ---------------------------------------------------------------------------------------------------------------------
// Handles
// ---------------------------------------------------------------------------------------------------------------------
namespace {
struct Store
{
    std::mutex m;                       // images and clips arrive from worker threads
    int next = 1;
    std::map<int, std::shared_ptr<Player>> players;
    std::map<int, std::shared_ptr<Recorder>> recorders;
    std::map<int, Image> images;
    std::map<int, Clip> clips;
    bool open = true;
};
// Never destroyed: other threads may outlive main
Store& store() { static auto* s = new Store; return *s; }

void startup()
{
    static std::once_flag once;
    std::call_once(once, [] { av_log_set_level(AV_LOG_ERROR); });
}

std::shared_ptr<Player> playerOf(int id)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.players.find(id);
    return it == s.players.end() ? nullptr : it->second;
}

// Recorders whose worker is done leave by themselves
std::shared_ptr<Recorder> recorderOf(int id)
{
    Store& s = store();
    std::shared_ptr<Recorder> gone;
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.recorders.find(id);
    if (it == s.recorders.end()) return nullptr;
    if (!it->second->over()) return it->second;
    gone = std::move(it->second);
    s.recorders.erase(it);
    disposeLater([gone = std::move(gone)]() mutable { gone.reset(); });
    return nullptr;
}

int noPlayer(int id) { return fail(Err::InvalidHandle, "No player " + std::to_string(id)); }
int noRecorder(int id) { return fail(Err::InvalidHandle, "No recorder " + std::to_string(id)); }

// The bytes of a GameMaker buffer from offset on; nullptr when the range is outside
std::uint8_t* range(gm::wire::GMBuffer& b, int offset, std::int64_t size)
{
    if (!b.data() || offset < 0 || size < 0 || static_cast<std::uint64_t>(offset) + static_cast<std::uint64_t>(size) > b.length()) return nullptr;
    return static_cast<std::uint8_t*>(b.data()) + offset;
}

int outside(std::int64_t size) { return fail(Err::BufferTooSmall, "The buffer needs " + std::to_string(size) + " bytes from the offset on"); }

std::string missing(std::string_view path) { return "No such file: " + std::string(path); }

template <class T> int keep(std::map<int, T> Store::* map, T&& value)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    if (!s.open) return 0;
    const int id = s.next++;
    (s.*map)[id] = std::move(value);
    return id;
}

template <class T> int readData(std::map<int, T> Store::* map, int id, gm::wire::GMBuffer& b, int offset, const char* what)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = (s.*map).find(id);
    if (it == (s.*map).end()) return fail(Err::InvalidHandle, std::string("No ") + what + " " + std::to_string(id));
    const auto& d = it->second.data;
    std::uint8_t* out = range(b, offset, static_cast<std::int64_t>(d.size()));
    if (!out) return outside(static_cast<std::int64_t>(d.size()));
    std::memcpy(out, d.data(), d.size());
    return static_cast<int>(d.size());
}

template <class T> int freeData(std::map<int, T> Store::* map, int id, const char* what)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    return (s.*map).erase(id) > 0 ? 0 : fail(Err::InvalidHandle, std::string("No ") + what + " " + std::to_string(id));
}
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------
bool ffmpeg_is_supported() { return true; }

std::string ffmpeg_get_version()
{
#if defined(_WIN32)
    const char* os = "windows";
#elif defined(__ANDROID__)
    const char* os = "android";
#elif defined(GMFFMPEG_IOS)
    const char* os = "ios";
#elif defined(__APPLE__)
    const char* os = "macos";
#else
    const char* os = "linux";
#endif
    return std::string("GMFFmpeg " GMFFMPEG_VERSION " (FFmpeg ") + av_version_info() + ", " + os + ")";
}

std::string ffmpeg_get_license() { return avcodec_license(); }
std::string ffmpeg_get_configuration() { return avcodec_configuration(); }
std::string ffmpeg_last_error() { return lastError(); }

#if defined(__ANDROID__)
static void androidLog(void*, int level, const char* fmt, va_list args)
{
    if (level <= av_log_get_level()) __android_log_vprint(level <= AV_LOG_ERROR ? ANDROID_LOG_ERROR : ANDROID_LOG_INFO, "GMFFmpeg", fmt, args);
}
#endif

std::int32_t ffmpeg_set_log_level(std::int32_t level)
{
    static constexpr int kLevels[] = { AV_LOG_QUIET, AV_LOG_ERROR, AV_LOG_WARNING, AV_LOG_INFO, AV_LOG_DEBUG };
    if (level < 0 || level > 4) return fail(Err::InvalidArgument, "level has to be 0 to 4");
    startup();
#if defined(__ANDROID__)
    av_log_set_callback(&androidLog);
#endif
    av_log_set_level(kLevels[level]);
    return 0;
}

std::int32_t ffmpeg_set_folders(std::string_view save, std::string_view included)
{
    startup();
    setFolders(save, included);
    return 0;
}

void ffmpeg_shutdown()
{
    Store& s = store();
    std::map<int, std::shared_ptr<Player>> players;
    std::map<int, std::shared_ptr<Recorder>> recorders;
    {
        std::lock_guard<std::mutex> lock(s.m);
        s.open = false;
        players.swap(s.players);
        recorders.swap(s.recorders);
        s.images.clear();
        s.clips.clear();
    }
    for (auto& p : players) p.second->silence();
    for (auto& r : recorders) { r.second->silence(); r.second->finish(); }
    players.clear();
    recorders.clear();   // waits until the files are complete
    stopJobs();
    audioShutdown();
    // Memory files stay: the game made them, and ffmpeg_included_file remembers theirs
    std::lock_guard<std::mutex> lock(s.m);
    s.images.clear();
    s.clips.clear();
    s.open = true;
}

std::int32_t ffmpeg_get_open_count()
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    std::size_t n = s.players.size() + s.images.size() + s.clips.size();
    for (const auto& r : s.recorders) n += r.second->over() ? 0 : 1;
    return static_cast<std::int32_t>(n);
}

std::string ffmpeg_find_video_encoder(std::int32_t codec, std::int32_t hardware)
{
    startup();
    if (codec < 0 || codec > static_cast<int>(VCodec::GIF) || hardware < 0 || hardware > 2) { fail(Err::InvalidArgument, "Unknown codec or hardware value"); return {}; }
    return findVideoEncoder(static_cast<VCodec>(codec), static_cast<Hw>(hardware));
}

std::string ffmpeg_memory_file_create(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size, std::string_view name)
{
    const std::uint8_t* data = size > 0 ? range(buffer, offset, size) : nullptr;
    if (!data) { fail(Err::InvalidArgument, "The bytes are outside the buffer"); return {}; }
    return memoryFileCreate(data, static_cast<std::size_t>(size), name);
}

std::int32_t ffmpeg_memory_file_free(std::string_view path)
{
    return memoryFileFree(path) ? 0 : fail(Err::InvalidHandle, "No such memory file: " + std::string(path));
}

// ---------------------------------------------------------------------------------------------------------------------
// Player
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t ffmpeg_player_open(std::string_view path, const std::optional<gm_structs::FFmpegPlayerOptions>& options, const gm::wire::GMFunction& callback)
{
    startup();
    PlayerConfig c;
    c.name = std::string(path);
    c.path = resolveInput(path);
    if (c.path.empty()) return fail(Err::NotFound, missing(path));
    if (options)
    {
        const auto& o = *options;
        c.autoplay = o.autoplay.value_or(c.autoplay);
        c.loop = o.loop.value_or(c.loop);
        c.volume = o.volume.value_or(c.volume);
        c.rate = o.playback_rate.value_or(c.rate);
        c.start = std::max(0.0, o.start_time.value_or(c.start));
        c.hardware = o.hardware.value_or(c.hardware);
        c.video = o.video.value_or(c.video);
        c.audio = o.audio.value_or(c.audio);
        c.audioTrack = o.audio_track.value_or(c.audioTrack);
        c.bufferFrames = std::clamp(o.buffer_frames.value_or(c.bufferFrames), 2, 32);
        c.timeout = o.network_timeout.value_or(c.timeout);
        c.headers = o.http_headers.value_or(std::string());
        if (!std::isfinite(c.rate) || !std::isfinite(c.volume) || !std::isfinite(c.start)) return fail(Err::InvalidArgument, "A number in the options is not finite");
        if (!c.video && !c.audio) return fail(Err::InvalidArgument, "Neither pictures nor sound to play");
    }
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const int id = s.next++;
    auto p = std::make_shared<Player>(id, std::move(c), callback);
    s.players[id] = p;
    p->start();
    return id;
}

std::int32_t ffmpeg_player_close(std::int32_t id)
{
    Store& s = store();
    std::shared_ptr<Player> p;
    {
        std::lock_guard<std::mutex> lock(s.m);
        const auto it = s.players.find(id);
        if (it != s.players.end()) { p = std::move(it->second); s.players.erase(it); }
    }
    if (!p) return noPlayer(id);
    p->silence();
    disposeLater([p = std::move(p)]() mutable { p.reset(); });
    return 0;
}

std::int32_t ffmpeg_player_play(std::int32_t id)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    p->play();
    return 0;
}

std::int32_t ffmpeg_player_pause(std::int32_t id)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    p->pause();
    return 0;
}

std::int32_t ffmpeg_player_get_state(std::int32_t id)
{
    const auto p = playerOf(id);
    return static_cast<std::int32_t>(p ? p->state() : State::Closed);
}

std::int32_t ffmpeg_player_seek(std::int32_t id, double seconds, bool accurate)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    if (!std::isfinite(seconds)) return fail(Err::InvalidArgument, "seconds is not a finite number");
    if (p->state() == State::Failed) return fail(Err::OpenFailed, "The player failed");
    if (p->opened() && !p->info().seekable) return fail(Err::NotSeekable, "This file or stream cannot be searched");
    p->seek(seconds, accurate);
    return 0;
}

std::int32_t ffmpeg_player_step(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->step() : noPlayer(id);
}

double ffmpeg_player_get_position(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->position() : 0.0;
}

double ffmpeg_player_get_duration(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->info().duration : 0.0;
}

std::int32_t ffmpeg_player_set_playback_rate(std::int32_t id, double rate)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    if (!(rate > 0) || !std::isfinite(rate)) return fail(Err::InvalidArgument, "rate has to be above 0");
    p->setRate(rate);
    return 0;
}

double ffmpeg_player_get_playback_rate(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->rate() : 0.0;
}

std::int32_t ffmpeg_player_set_loop(std::int32_t id, bool loop)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    p->setLoop(loop);
    return 0;
}

bool ffmpeg_player_get_loop(std::int32_t id)
{
    const auto p = playerOf(id);
    return p && p->loop();
}

std::int32_t ffmpeg_player_set_volume(std::int32_t id, double volume)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    if (!(volume >= 0) || !std::isfinite(volume)) return fail(Err::InvalidArgument, "volume has to be 0 or more");
    p->setVolume(volume);
    return 0;
}

double ffmpeg_player_get_volume(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->volume() : 0.0;
}

std::optional<gm_structs::FFmpegMediaInfo> ffmpeg_player_get_info(std::int32_t id)
{
    const auto p = playerOf(id);
    if (!p) { noPlayer(id); return std::nullopt; }
    if (!p->opened()) { fail(Err::NotReady, "The player is still opening"); return std::nullopt; }
    return p->info();
}

std::optional<gm_structs::FFmpegPlayerStats> ffmpeg_player_get_stats(std::int32_t id)
{
    const auto p = playerOf(id);
    if (!p) { noPlayer(id); return std::nullopt; }
    return p->stats();
}

std::int32_t ffmpeg_player_update(std::int32_t id)
{
    const auto p = playerOf(id);
    return p ? p->update() : noPlayer(id);
}

std::optional<gm_structs::FFmpegFrameInfo> ffmpeg_player_get_frame_info(std::int32_t id)
{
    const auto p = playerOf(id);
    if (!p) { noPlayer(id); return std::nullopt; }
    const Picture* f = p->current();
    if (!f) { fail(Err::NotReady, "No picture yet"); return std::nullopt; }
    gm_structs::FFmpegFrameInfo i{};
    i.pixel_format = f->format;
    i.width = f->width;
    i.height = f->height;
    i.packed_width = f->stride / 4;
    i.packed_height = f->rows;
    i.bytes = static_cast<std::int32_t>(f->data.size());
    i.rotation = p->rotation();
    i.time = f->pts;
    i.serial = p->currentSerial();
    i.y_offset = f->yOffset;
    i.y_scale = f->yScale;
    i.r_v = f->rv;
    i.g_u = f->gu;
    i.g_v = f->gv;
    i.b_u = f->bu;
    return i;
}

std::int32_t ffmpeg_player_read_frame(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    const Picture* f = p->current();
    if (!f) return fail(Err::NotReady, "No picture yet");
    std::uint8_t* out = range(buffer, offset, static_cast<std::int64_t>(f->data.size()));
    if (!out) return outside(static_cast<std::int64_t>(f->data.size()));
    std::memcpy(out, f->data.data(), f->data.size());
    return static_cast<std::int32_t>(f->data.size());
}

std::int32_t ffmpeg_player_read_frame_rgba(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height)
{
    const auto p = playerOf(id);
    if (!p) return noPlayer(id);
    if (width < 1 || height < 1 || width > 16384 || height > 16384) return fail(Err::InvalidArgument, "Bad size");
    const Picture* f = p->current();
    if (!f) return fail(Err::NotReady, "No picture yet");
    const std::int64_t size = static_cast<std::int64_t>(width) * height * 4;
    std::uint8_t* out = range(buffer, offset, size);
    if (!out) return outside(size);
    if (!pictureToRgba(*f, p->rotation(), width, height, out)) return fail(Err::DecodeFailed, "The picture could not be converted");
    return static_cast<std::int32_t>(size);
}

// ---------------------------------------------------------------------------------------------------------------------
// Files
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t ffmpeg_probe(std::string_view path, const gm::wire::GMFunction& callback)
{
    startup();
    runJob([name = std::string(path), file = resolveInput(path), callback](const std::atomic<bool>& abort)
    {
        gm_structs::FFmpegProbeResult r{};
        r.path = name;
        std::string message;
        Err e = Err::NotFound;
        Input in;
        if (file.empty()) message = missing(name);
        else e = in.open(file, message, &abort, 15);
        if (e == Err::Ok) r.info = in.info();
        r.success = e == Err::Ok;
        r.error = static_cast<std::int32_t>(e);
        r.message = message;
        callback.call(r);
    });
    return 0;
}

std::int32_t ffmpeg_thumbnail(std::string_view path, double seconds, std::int32_t maxW, std::int32_t maxH, const gm::wire::GMFunction& callback)
{
    startup();
    if (!std::isfinite(seconds) || maxW < 0 || maxH < 0) return fail(Err::InvalidArgument, "Bad time or size");
    runJob([=, name = std::string(path), file = resolveInput(path)](const std::atomic<bool>& abort)
    {
        gm_structs::FFmpegThumbnailResult r{};
        r.path = name;
        std::string message;
        Image image;
        Err e = Err::NotFound;
        if (file.empty()) message = missing(name);
        else e = readThumbnail(file, seconds, maxW, maxH, abort, image, message);
        if (e == Err::Ok)
        {
            r.width = image.width;
            r.height = image.height;
            r.time = image.time;
            r.image = keep(&Store::images, std::move(image));
            if (r.image == 0) e = Err::Cancelled;
        }
        r.success = e == Err::Ok;
        r.error = static_cast<std::int32_t>(e);
        r.message = message;
        callback.call(r);
    });
    return 0;
}

std::int32_t ffmpeg_image_read(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset) { return readData(&Store::images, id, buffer, offset, "image"); }
std::int32_t ffmpeg_image_free(std::int32_t id) { return freeData(&Store::images, id, "image"); }

std::int32_t ffmpeg_audio_clip_load(std::string_view path, std::int32_t rate, std::int32_t channels, const gm::wire::GMFunction& callback)
{
    startup();
    if (rate < 0 || rate > 192000 || (rate > 0 && rate < 1000) || channels < 0 || channels > 2) return fail(Err::InvalidArgument, "Bad sample rate or channels");
    runJob([=, name = std::string(path), file = resolveInput(path)](const std::atomic<bool>& abort)
    {
        gm_structs::FFmpegAudioClipResult r{};
        r.path = name;
        std::string message;
        Clip clip;
        Err e = Err::NotFound;
        if (file.empty()) message = missing(name);
        else e = readClip(file, rate, channels, abort, clip, message);
        if (e == Err::Ok)
        {
            r.sample_rate = clip.rate;
            r.channels = clip.channels;
            r.bytes = static_cast<std::int32_t>(clip.data.size());
            r.duration = clip.duration();
            r.clip = keep(&Store::clips, std::move(clip));
            if (r.clip == 0) e = Err::Cancelled;
        }
        r.success = e == Err::Ok;
        r.error = static_cast<std::int32_t>(e);
        r.message = message;
        callback.call(r);
    });
    return 0;
}

std::int32_t ffmpeg_audio_clip_read(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset) { return readData(&Store::clips, id, buffer, offset, "clip"); }
std::int32_t ffmpeg_audio_clip_free(std::int32_t id) { return freeData(&Store::clips, id, "clip"); }

// ---------------------------------------------------------------------------------------------------------------------
// Recorder
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t ffmpeg_recorder_start(std::string_view path, std::int32_t width, std::int32_t height, const std::optional<gm_structs::FFmpegRecorderOptions>& options,
    const gm::wire::GMFunction& callback)
{
    startup();
    RecorderConfig c;
    c.path = resolveOutput(path);
    if (c.path.empty()) return fail(Err::InvalidArgument, "Not a file name: " + std::string(path));
    c.width = width;
    c.height = height;
    const bool gif = std::string_view(muxerForPath(c.path) ? muxerForPath(c.path) : "") == "gif";
    if (gif) c.fps = 15;
    bool sound = false;
    ACodec codec = ACodec::Auto;
    if (options)
    {
        const auto& o = *options;
        c.fps = o.frame_rate.value_or(c.fps);
        c.videoCodec = o.video_codec.value_or(c.videoCodec);
        c.videoBitrate = std::clamp(o.video_bitrate.value_or(0), 0, 2000000) * 1000;
        c.keyframes = std::max(0, o.keyframe_interval.value_or(0));
        c.hardware = o.hardware.value_or(c.hardware);
        c.alpha = o.alpha.value_or(false);
        codec = o.audio_codec.value_or(ACodec::Auto);
        c.capture = o.audio_capture.value_or(c.capture);
        sound = o.audio.value_or(c.capture != gm_enums::FFmpegAudioCapture::None || (o.audio_codec.has_value() && codec != ACodec::None));
        c.audioBitrate = std::clamp(o.audio_bitrate.value_or(0), 0, 2000) * 1000;
        c.sampleRate = o.sample_rate.value_or(c.sampleRate);
        c.channels = o.channels.value_or(c.channels);
        c.realtime = o.realtime.value_or(true);
        c.queue = o.queue_frames.value_or(c.queue);
        c.title = o.title.value_or(std::string());
        c.gifLocal = o.gif_local_palettes.value_or(false);
    }
    c.audioCodec = sound ? codec : ACodec::None;
    std::string message;
    if (const Err e = prepareRecorder(c, message); e != Err::Ok) return fail(e, message);
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const int id = s.next++;
    auto r = std::make_shared<Recorder>(id, std::move(c), callback);
    s.recorders[id] = r;
    r->start();
    return id;
}

std::int32_t ffmpeg_recorder_finish(std::int32_t id)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    r->finish();
    return 0;
}

std::int32_t ffmpeg_recorder_cancel(std::int32_t id)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    r->cancel();
    return 0;
}

bool ffmpeg_recorder_is_open(std::int32_t id) { return recorderOf(id) != nullptr; }

std::int32_t ffmpeg_recorder_set_paused(std::int32_t id, bool paused)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    r->setPaused(paused);
    return 0;
}

bool ffmpeg_recorder_is_frame_due(std::int32_t id)
{
    const auto r = recorderOf(id);
    return r && r->frameDue();
}

std::int32_t ffmpeg_recorder_get_pixel_format(std::int32_t id)
{
    const auto r = recorderOf(id);
    return r ? static_cast<std::int32_t>(r->wantedFormat()) : noRecorder(id);
}

std::int32_t ffmpeg_recorder_get_width(std::int32_t id)
{
    const auto r = recorderOf(id);
    return r ? r->width() : noRecorder(id);
}

std::int32_t ffmpeg_recorder_get_height(std::int32_t id)
{
    const auto r = recorderOf(id);
    return r ? r->height() : noRecorder(id);
}

std::int32_t ffmpeg_recorder_add_frame(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t format)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    if (format < 0 || format > static_cast<int>(PixFmt::PackedI420Alpha)) return fail(Err::InvalidArgument, "Unknown pixel format");
    const std::uint8_t* data = range(buffer, offset, 0);
    if (!data) return fail(Err::BufferTooSmall, "The offset is outside the buffer");
    return r->addFrame(data, static_cast<std::size_t>(buffer.length()) - static_cast<std::size_t>(offset), static_cast<PixFmt>(format));
}

std::int32_t ffmpeg_recorder_add_audio(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t bytes, std::int32_t format, std::int32_t rate, std::int32_t channels)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    const std::uint8_t* data = range(buffer, offset, bytes);
    if (!data) return fail(Err::BufferTooSmall, "The sound is outside the buffer");
    return r->addAudio(data, bytes, static_cast<gm_enums::FFmpegSampleFormat>(format), rate, channels);
}

std::int32_t ffmpeg_recorder_mix_audio(std::int32_t id, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t bytes, std::int32_t format, std::int32_t rate,
    std::int32_t channels, double gain, double delay)
{
    const auto r = recorderOf(id);
    if (!r) return noRecorder(id);
    const std::uint8_t* data = range(buffer, offset, bytes);
    if (!data) return fail(Err::BufferTooSmall, "The sound is outside the buffer");
    return r->mixAudio(data, bytes, static_cast<gm_enums::FFmpegSampleFormat>(format), rate, channels, gain, delay);
}

std::optional<gm_structs::FFmpegRecorderStats> ffmpeg_recorder_get_stats(std::int32_t id)
{
    const auto r = recorderOf(id);
    if (!r) { noRecorder(id); return std::nullopt; }
    return r->stats();
}
