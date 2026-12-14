#include "ff_common.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <condition_variable>
#include <cstring>
#include <deque>
#include <filesystem>
#include <map>
#include <thread>

namespace fs = std::filesystem;

namespace gmff {

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------
static std::mutex g_errorMutex;
static std::string g_error;

int fail(Err e, const std::string& message)
{
    std::lock_guard<std::mutex> lock(g_errorMutex);
    g_error = message;
    return static_cast<int>(e);
}

std::string lastError()
{
    std::lock_guard<std::mutex> lock(g_errorMutex);
    return g_error;
}

std::string avText(int averror)
{
    char buf[AV_ERROR_MAX_STRING_SIZE] = {};
    av_strerror(averror, buf, sizeof buf);
    return buf;
}

Err mapError(int e, Err fallback)
{
    if (e == AVERROR(ENOENT) || e == AVERROR_HTTP_NOT_FOUND || e == AVERROR_HTTP_FORBIDDEN || e == AVERROR_HTTP_UNAUTHORIZED
        || e == AVERROR_HTTP_BAD_REQUEST || e == AVERROR_HTTP_OTHER_4XX || e == AVERROR_HTTP_SERVER_ERROR)
        return Err::NotFound;
    if (e == AVERROR_INVALIDDATA || e == AVERROR_DECODER_NOT_FOUND || e == AVERROR_DEMUXER_NOT_FOUND || e == AVERROR_PROTOCOL_NOT_FOUND)
        return Err::UnsupportedFormat;
    if (e == AVERROR(ETIMEDOUT) || e == AVERROR(ECONNREFUSED) || e == AVERROR(ECONNRESET) || e == AVERROR(EHOSTUNREACH) || e == AVERROR(ENETUNREACH))
        return Err::Network;
    if (e == AVERROR(ENOSPC)) return Err::WriteFailed;
    if (e == AVERROR_EXIT) return Err::Cancelled;
    return fallback;
}

// ---------------------------------------------------------------------------------------------------------------------
// Names
// ---------------------------------------------------------------------------------------------------------------------
static std::mutex g_pathMutex;
static std::string g_save, g_included;

static bool exists(const std::string& p)
{
    std::error_code ec;
    return fs::is_regular_file(fs::u8path(p), ec);
}

static std::string withSlash(std::string_view s)
{
    std::string r(s);
    if (!r.empty() && r.back() != '/' && r.back() != '\\') r += '/';
    return r;
}

void setFolders(std::string_view save, std::string_view included)
{
    std::lock_guard<std::mutex> lock(g_pathMutex);
    g_save = withSlash(save);
    g_included = withSlash(included);
}

bool isUrl(std::string_view p)
{
    const auto n = p.find("://");
    if (n == std::string_view::npos || n < 2) return false;   // "C://" is a drive
    return std::all_of(p.begin(), p.begin() + static_cast<std::ptrdiff_t>(n),
        [](unsigned char c) { return std::isalnum(c) || c == '+' || c == '-' || c == '.'; });
}

static bool isMemory(std::string_view p) { return p.substr(0, 7) == "memory:"; }

static bool isAbsolute(std::string_view p)
{
    if (p.empty()) return false;
    if (p[0] == '/' || p[0] == '\\') return true;
    return p.size() > 2 && std::isalpha(static_cast<unsigned char>(p[0])) && p[1] == ':';
}

static std::string lower(std::string s)
{
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return s;
}

std::string resolveInput(std::string_view path)
{
    const std::string p(path);
    if (p.empty()) return {};
    if (isMemory(p) || isUrl(p) || p.compare(0, 5, "data:") == 0) return p;
    // "file:" keeps FFmpeg from taking the text before a ':' in a name for a protocol
    if (isAbsolute(p)) return exists(p) ? "file:" + p : std::string();
    std::lock_guard<std::mutex> lock(g_pathMutex);
    if (exists(g_save + p)) return "file:" + g_save + p;
    if (exists(g_included + p)) return "file:" + g_included + p;
    // GameMaker stores included files in lower case on macOS and iOS
    if (exists(g_included + lower(p))) return "file:" + g_included + lower(p);
    return {};
}

std::string resolveOutput(std::string_view path)
{
    std::string p(path);
    if (p.empty() || isUrl(p) || isMemory(p)) return {};
    if (!isAbsolute(p))
    {
        std::lock_guard<std::mutex> lock(g_pathMutex);
        p = g_save + p;
    }
    std::error_code ec;
    const auto parent = fs::u8path(p).parent_path();
    if (!parent.empty()) fs::create_directories(parent, ec);
    return p;
}

// ---------------------------------------------------------------------------------------------------------------------
// Memory files
// ---------------------------------------------------------------------------------------------------------------------
static std::mutex g_memMutex;
static std::map<std::string, Bytes> g_mem;
static int g_memNext = 1;

std::string memoryFileCreate(const std::uint8_t* data, std::size_t size, std::string_view name)
{
    auto bytes = std::make_shared<std::vector<std::uint8_t>>(data, data + size);
    std::lock_guard<std::mutex> lock(g_memMutex);
    std::string path = "memory:" + std::to_string(g_memNext++) + "/" + (name.empty() ? std::string("file") : std::string(name));
    g_mem[path] = std::move(bytes);
    return path;
}

bool memoryFileFree(std::string_view path)
{
    std::lock_guard<std::mutex> lock(g_memMutex);
    return g_mem.erase(std::string(path)) > 0;
}

void memoryFileClear()
{
    std::lock_guard<std::mutex> lock(g_memMutex);
    g_mem.clear();
}

static Bytes memoryFile(const std::string& path)
{
    std::lock_guard<std::mutex> lock(g_memMutex);
    const auto it = g_mem.find(path);
    return it == g_mem.end() ? nullptr : it->second;
}

// ---------------------------------------------------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------------------------------------------------
int Input::interrupt(void* self)
{
    const auto* in = static_cast<Input*>(self);
    if (in->abort_ && in->abort_->load(std::memory_order_relaxed)) return 1;
    return in->network_ && in->deadline_ > 0 && nowSeconds() > in->deadline_;
}

int Input::memRead(void* self, std::uint8_t* buf, int size)
{
    auto* in = static_cast<Input*>(self);
    const std::size_t left = in->data_->size() - in->pos_;
    if (left == 0) return AVERROR_EOF;
    const std::size_t n = std::min(left, static_cast<std::size_t>(size));
    std::memcpy(buf, in->data_->data() + in->pos_, n);
    in->pos_ += n;
    return static_cast<int>(n);
}

std::int64_t Input::memSeek(void* self, std::int64_t offset, int whence)
{
    auto* in = static_cast<Input*>(self);
    const auto size = static_cast<std::int64_t>(in->data_->size());
    if (whence & AVSEEK_SIZE) return size;
    switch (whence & ~AVSEEK_FORCE)
    {
        case SEEK_SET: break;
        case SEEK_CUR: offset += static_cast<std::int64_t>(in->pos_); break;
        case SEEK_END: offset += size; break;
        default: return AVERROR(EINVAL);
    }
    if (offset < 0 || offset > size) return AVERROR(EINVAL);
    in->pos_ = static_cast<std::size_t>(offset);
    return offset;
}

Err Input::open(const std::string& path, std::string& message, const std::atomic<bool>* abortFlag, double timeout, const std::string& headers)
{
    close();
    path_ = path;
    headers_ = headers;
    abort_ = abortFlag;
    timeout_ = timeout > 0 ? timeout : 15;
    network_ = isUrl(path);

    std::string name = path;
    if (isMemory(path))
    {
        data_ = memoryFile(path);
        if (!data_ || data_->empty()) { message = "No such memory file: " + path; return Err::NotFound; }
        pos_ = 0;
    }
#if !defined(GMFFMPEG_HAS_TLS)
    if (lower(path.substr(0, 8)) == "https://")
    {
        message = "https is not included on this platform: download the file with http_get_file, then open it";
        return Err::Unsupported;
    }
#endif
    fmt_ = avformat_alloc_context();
    if (!fmt_) { message = "Out of memory"; return Err::OpenFailed; }
    fmt_->interrupt_callback.callback = &Input::interrupt;
    fmt_->interrupt_callback.opaque = this;
    if (data_)
    {
        constexpr int kIo = 64 * 1024;
        auto* buf = static_cast<std::uint8_t*>(av_malloc(kIo));
        io_ = avio_alloc_context(buf, kIo, 0, this, &Input::memRead, nullptr, &Input::memSeek);
        fmt_->pb = io_;
        fmt_->flags |= AVFMT_FLAG_CUSTOM_IO;
        name = path.substr(path.find('/') + 1);
    }

    AVDictionary* opts = nullptr;
    // A remote playlist must not be able to read the player's files
    av_dict_set(&opts, "protocol_whitelist", network_ ? "http,https,tls,tcp,crypto,data,hls" : "file,http,https,tls,tcp,crypto,data,hls", 0);
    if (network_)
    {
        av_dict_set(&opts, "user_agent", "GMFFmpeg/" GMFFMPEG_VERSION, 0);
        av_dict_set(&opts, "reconnect", "1", 0);
        av_dict_set(&opts, "reconnect_delay_max", "4", 0);
        if (!headers.empty()) av_dict_set(&opts, "headers", headers.c_str(), 0);
    }
    deadline_ = nowSeconds() + timeout_;
    int r = avformat_open_input(&fmt_, name.c_str(), nullptr, &opts);
    av_dict_free(&opts);
    if (r < 0)
    {
        fmt_ = nullptr;   // avformat_open_input freed it
        const bool late = network_ && nowSeconds() > deadline_;
        const Err e = late ? Err::Network : mapError(r, network_ ? Err::Network : Err::OpenFailed);
        message = "Could not open " + path + ": " + (late ? std::string("timed out") : avText(r));
        close();
        return e;
    }
    deadline_ = nowSeconds() + timeout_;
    r = avformat_find_stream_info(fmt_, nullptr);
    if (r < 0)
    {
        message = "Could not read " + path + ": " + avText(r);
        const Err e = mapError(r, Err::UnsupportedFormat);
        close();
        return e;
    }
    if (videoStream() < 0 && coverStream() < 0 && audioStreams().empty())
    {
        message = "No pictures or sound this build can decode in " + path;
        close();
        return Err::UnsupportedFormat;
    }
    start_ = fmt_->start_time != AV_NOPTS_VALUE ? static_cast<double>(fmt_->start_time) / AV_TIME_BASE : 0.0;
    return Err::Ok;
}

void Input::close()
{
    if (fmt_) avformat_close_input(&fmt_);
    if (io_)
    {
        av_freep(&io_->buffer);
        avio_context_free(&io_);
    }
    data_.reset();
    pos_ = 0;
}

Err Input::reopen(std::string& message)
{
    const std::string path = path_, headers = headers_;
    const Bytes keep = data_;   // the memory file may have been freed meanwhile
    if (keep)
    {
        std::lock_guard<std::mutex> lock(g_memMutex);
        g_mem.emplace(path, keep);
    }
    return open(path, message, abort_, timeout_, headers);
}

int Input::read(AVPacket* pkt)
{
    deadline_ = nowSeconds() + timeout_;
    return av_read_frame(fmt_, pkt);
}

int Input::seek(double seconds)
{
    deadline_ = nowSeconds() + timeout_;
    const auto ts = static_cast<std::int64_t>((seconds + start_) * AV_TIME_BASE);
    int r = avformat_seek_file(fmt_, -1, INT64_MIN, ts, ts, 0);
    if (r < 0) r = avformat_seek_file(fmt_, -1, INT64_MIN, ts, INT64_MAX, 0);
    if (r < 0) r = av_seek_frame(fmt_, -1, ts, AVSEEK_FLAG_BACKWARD);
    return r;
}

double Input::duration() const
{
    return fmt_ && fmt_->duration != AV_NOPTS_VALUE && fmt_->duration > 0 ? static_cast<double>(fmt_->duration) / AV_TIME_BASE : 0.0;
}

bool Input::seekable() const
{
    if (!fmt_) return false;
    if (fmt_->ctx_flags & AVFMTCTX_UNSEEKABLE) return false;
    return !fmt_->pb || (fmt_->pb->seekable & AVIO_SEEKABLE_NORMAL) || (network_ && duration() > 0);
}

static bool isCover(const AVStream* st) { return (st->disposition & AV_DISPOSITION_ATTACHED_PIC) != 0; }
static bool decodable(const AVStream* st) { return avcodec_find_decoder(st->codecpar->codec_id) != nullptr; }

int Input::videoStream() const
{
    int best = -1;
    std::int64_t score = -1;
    for (unsigned i = 0; fmt_ && i < fmt_->nb_streams; ++i)
    {
        const AVStream* st = fmt_->streams[i];
        if (st->codecpar->codec_type != AVMEDIA_TYPE_VIDEO || isCover(st) || !decodable(st) || st->codecpar->width <= 0) continue;
        std::int64_t s = static_cast<std::int64_t>(st->codecpar->width) * st->codecpar->height;
        if (st->disposition & AV_DISPOSITION_DEFAULT) s += std::int64_t(1) << 40;
        if (s > score) { score = s; best = static_cast<int>(i); }
    }
    return best;
}

int Input::coverStream() const
{
    for (unsigned i = 0; fmt_ && i < fmt_->nb_streams; ++i)
        if (fmt_->streams[i]->codecpar->codec_type == AVMEDIA_TYPE_VIDEO && isCover(fmt_->streams[i]) && decodable(fmt_->streams[i]))
            return static_cast<int>(i);
    return -1;
}

std::vector<int> Input::audioStreams() const
{
    std::vector<int> r;
    for (unsigned i = 0; fmt_ && i < fmt_->nb_streams; ++i)
    {
        const AVCodecParameters* p = fmt_->streams[i]->codecpar;
        if (p->codec_type == AVMEDIA_TYPE_AUDIO && p->sample_rate > 0 && decodable(fmt_->streams[i])) r.push_back(static_cast<int>(i));
    }
    return r;
}

int Input::defaultAudioStream() const
{
    const auto all = audioStreams();
    if (all.empty()) return -1;
    for (const int i : all)
        if (fmt_->streams[i]->disposition & AV_DISPOSITION_DEFAULT) return i;
    return all.front();
}

int rotationOf(const AVStream* st)
{
    const AVPacketSideData* sd =
        av_packet_side_data_get(st->codecpar->coded_side_data, st->codecpar->nb_coded_side_data, AV_PKT_DATA_DISPLAYMATRIX);
    if (!sd || sd->size < 9 * sizeof(std::int32_t)) return 0;
    const double ccw = av_display_rotation_get(reinterpret_cast<const std::int32_t*>(sd->data));
    if (std::isnan(ccw)) return 0;
    const int cw = static_cast<int>(std::lround(-ccw / 90.0)) * 90;
    return ((cw % 360) + 360) % 360;
}

bool streamHasAlpha(const AVStream* st)
{
    const AVDictionaryEntry* e = av_dict_get(st->metadata, "alpha_mode", nullptr, 0);
    if (e && std::strcmp(e->value, "1") == 0) return true;
    const AVPixFmtDescriptor* d = av_pix_fmt_desc_get(static_cast<AVPixelFormat>(st->codecpar->format));
    return d && ((d->flags & AV_PIX_FMT_FLAG_ALPHA) || (d->flags & AV_PIX_FMT_FLAG_PAL));
}

static std::string tagOf(const AVDictionary* d, const char* key)
{
    const AVDictionaryEntry* e = av_dict_get(d, key, nullptr, 0);
    return e ? std::string(e->value) : std::string();
}

static std::int32_t clampInt(std::int64_t v) { return static_cast<std::int32_t>(std::clamp<std::int64_t>(v, 0, INT32_MAX)); }

static void addTags(const AVDictionary* d, std::vector<gm_structs::FFmpegTag>& out)
{
    const AVDictionaryEntry* e = nullptr;
    while ((e = av_dict_iterate(d, e)) != nullptr)
    {
        gm_structs::FFmpegTag t{};
        t.key = lower(e->key);
        if (t.key == "major_brand" || t.key == "minor_version" || t.key == "compatible_brands") continue;   // MP4's inner workings
        t.text = e->value;
        out.push_back(std::move(t));
    }
}

gm_structs::FFmpegMediaInfo Input::info() const
{
    gm_structs::FFmpegMediaInfo r{};
    if (!fmt_) return r;
    r.format = fmt_->iformat->name;
    r.duration = duration();
    r.bit_rate = clampInt(fmt_->bit_rate);
    r.seekable = seekable();
    const int v = videoStream();
    r.has_video = v >= 0;
    if (v >= 0)
    {
        AVStream* st = fmt_->streams[v];
        const AVCodecParameters* p = st->codecpar;
        r.coded_width = p->width;
        r.coded_height = p->height;
        r.rotation = rotationOf(st);
        int w = p->width, h = p->height;
        const AVRational sar = av_guess_sample_aspect_ratio(fmt_, st, nullptr);
        if (sar.num > 0 && sar.den > 0 && sar.num != sar.den) w = std::max(1, static_cast<int>(std::lround(w * av_q2d(sar))));
        if (r.rotation == 90 || r.rotation == 270) std::swap(w, h);
        r.width = w;
        r.height = h;
        const AVRational fr = av_guess_frame_rate(fmt_, st, nullptr);
        r.frame_rate = fr.num > 0 && fr.den > 0 ? av_q2d(fr) : 0.0;
        r.video_codec = avcodec_get_name(p->codec_id);
        const char* prof = avcodec_profile_name(p->codec_id, p->profile);
        r.video_profile = prof ? prof : "";
        r.video_bit_rate = clampInt(p->bit_rate);
        const auto pf = static_cast<AVPixelFormat>(p->format);
        const char* pn = av_get_pix_fmt_name(pf);
        r.pixel_format = pn ? pn : "";
        const AVPixFmtDescriptor* d = av_pix_fmt_desc_get(pf);
        r.bit_depth = d ? d->comp[0].depth : 8;
        r.has_alpha = streamHasAlpha(st);
        r.is_hdr = p->color_trc == AVCOL_TRC_SMPTE2084 || p->color_trc == AVCOL_TRC_ARIB_STD_B67;
    }
    const auto audio = audioStreams();
    r.has_audio = !audio.empty();
    for (const int i : audio)
    {
        const AVStream* st = fmt_->streams[i];
        gm_structs::FFmpegAudioTrack t{};
        t.codec = avcodec_get_name(st->codecpar->codec_id);
        t.sample_rate = st->codecpar->sample_rate;
        t.channels = st->codecpar->ch_layout.nb_channels;
        t.bit_rate = clampInt(st->codecpar->bit_rate);
        t.language = tagOf(st->metadata, "language");
        if (t.language == "und") t.language.clear();
        t.title = tagOf(st->metadata, "title");
        r.audio_tracks.push_back(std::move(t));
    }
    addTags(fmt_->metadata, r.tags);
    if (r.tags.empty() && !r.has_video && !audio.empty()) addTags(fmt_->streams[audio.front()]->metadata, r.tags);   // Ogg
    for (unsigned i = 0; i < fmt_->nb_chapters; ++i)
    {
        const AVChapter* c = fmt_->chapters[i];
        gm_structs::FFmpegChapter o{};
        o.title = tagOf(c->metadata, "title");
        o.start_time = static_cast<double>(c->start) * av_q2d(c->time_base);
        o.end_time = static_cast<double>(c->end) * av_q2d(c->time_base);
        r.chapters.push_back(std::move(o));
    }
    return r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Decoders
// ---------------------------------------------------------------------------------------------------------------------
const AVCodec* softwareDecoder(const AVStream* st)
{
    // FFmpeg's own VP8 / VP9 decoders ignore the transparency layer; libvpx's do not
    if (streamHasAlpha(st))
    {
        const char* name = nullptr;
        if (st->codecpar->codec_id == AV_CODEC_ID_VP9) name = "libvpx-vp9";
        else if (st->codecpar->codec_id == AV_CODEC_ID_VP8) name = "libvpx";
        if (name)
            if (const AVCodec* c = avcodec_find_decoder_by_name(name)) return c;
    }
    return avcodec_find_decoder(st->codecpar->codec_id);
}

static AVPixelFormat pickHwFormat(AVCodecContext* ctx, const AVPixelFormat* list)
{
    const auto want = *static_cast<AVPixelFormat*>(ctx->opaque);
    for (const AVPixelFormat* p = list; *p != AV_PIX_FMT_NONE; ++p)
        if (*p == want) return *p;
    // The device cannot do this profile: the CPU takes over
    for (const AVPixelFormat* p = list; *p != AV_PIX_FMT_NONE; ++p)
    {
        const AVPixFmtDescriptor* d = av_pix_fmt_desc_get(*p);
        if (d && !(d->flags & AV_PIX_FMT_FLAG_HWACCEL)) return *p;
    }
    return AV_PIX_FMT_NONE;
}

CodecPtr openDecoder(const AVStream* st, const AVCodec* codec, AVBufferRef* hwDevice, AVPixelFormat* hwFormat, int& err)
{
    err = AVERROR_DECODER_NOT_FOUND;
    if (!codec) return nullptr;
    CodecPtr ctx(avcodec_alloc_context3(codec));
    if (!ctx) { err = AVERROR(ENOMEM); return nullptr; }
    err = avcodec_parameters_to_context(ctx.get(), st->codecpar);
    if (err < 0) return nullptr;
    ctx->pkt_timebase = st->time_base;
    if (hwDevice)
    {
        ctx->hw_device_ctx = av_buffer_ref(hwDevice);
        ctx->opaque = hwFormat;
        ctx->get_format = &pickHwFormat;
        ctx->thread_count = 1;
        ctx->extra_hw_frames = 4;
    }
    else if (codec->type == AVMEDIA_TYPE_VIDEO)
    {
        ctx->thread_count = std::clamp(static_cast<int>(std::thread::hardware_concurrency()) - 1, 1, 8);
        ctx->thread_type = FF_THREAD_FRAME | FF_THREAD_SLICE;
    }
    err = avcodec_open2(ctx.get(), codec, nullptr);
    if (err < 0) return nullptr;
    return ctx;
}

// ---------------------------------------------------------------------------------------------------------------------
// Pictures
// ---------------------------------------------------------------------------------------------------------------------
static int strideOf(int width) { return (width + 7) & ~7; }

void layoutPicture(Picture& p, PixFmt format, int width, int height)
{
    p.format = format;
    p.width = width;
    p.height = height;
    const int half = (height + 1) / 2;
    switch (format)
    {
        case PixFmt::Rgba: p.stride = width * 4; p.rows = height; break;
        case PixFmt::PackedI420:
        case PixFmt::PackedNv12: p.stride = strideOf(width); p.rows = height + half; break;
        case PixFmt::PackedI420Alpha: p.stride = strideOf(width); p.rows = height + half + height; break;
    }
    p.data.resize(static_cast<std::size_t>(p.stride) * static_cast<std::size_t>(p.rows));
}

void viewPacked(AVFrame* f, PixFmt format, int width, int height, const std::uint8_t* data)
{
    auto* d = const_cast<std::uint8_t*>(data);
    f->width = width;
    f->height = height;
    if (format == PixFmt::Rgba)
    {
        f->format = AV_PIX_FMT_RGBA;
        f->data[0] = d;
        f->linesize[0] = width * 4;
        return;
    }
    const int stride = strideOf(width), half = (height + 1) / 2;
    f->data[0] = d;
    f->linesize[0] = stride;
    f->data[1] = d + static_cast<std::ptrdiff_t>(stride) * height;
    f->linesize[1] = stride;
    if (format == PixFmt::PackedNv12) { f->format = AV_PIX_FMT_NV12; return; }
    f->data[2] = f->data[1] + stride / 2;
    f->linesize[2] = stride;
    f->format = AV_PIX_FMT_YUV420P;
    if (format == PixFmt::PackedI420Alpha)
    {
        f->format = AV_PIX_FMT_YUVA420P;
        f->data[3] = f->data[1] + static_cast<std::ptrdiff_t>(stride) * half;
        f->linesize[3] = stride;
    }
}

static AVColorSpace spaceOf(const AVFrame* f)
{
    if (f->colorspace != AVCOL_SPC_UNSPECIFIED && f->colorspace != AVCOL_SPC_RGB) return f->colorspace;
    return f->height >= 720 ? AVCOL_SPC_BT709 : AVCOL_SPC_SMPTE170M;
}

// The yuvj formats are old names for "the same layout, full range": swscale wants the plain ones
static AVPixelFormat plainFormat(int f)
{
    switch (f)
    {
        case AV_PIX_FMT_YUVJ420P: return AV_PIX_FMT_YUV420P;
        case AV_PIX_FMT_YUVJ422P: return AV_PIX_FMT_YUV422P;
        case AV_PIX_FMT_YUVJ444P: return AV_PIX_FMT_YUV444P;
        case AV_PIX_FMT_YUVJ440P: return AV_PIX_FMT_YUV440P;
        default: return static_cast<AVPixelFormat>(f);
    }
}

static bool fullRange(const AVFrame* f) { return f->color_range == AVCOL_RANGE_JPEG || plainFormat(f->format) != f->format; }

static void setColours(Picture& p, AVColorSpace space, bool full)
{
    double kr = 0.299, kb = 0.114;
    if (space == AVCOL_SPC_BT709) { kr = 0.2126; kb = 0.0722; }
    else if (space == AVCOL_SPC_BT2020_NCL || space == AVCOL_SPC_BT2020_CL) { kr = 0.2627; kb = 0.0593; }
    const double kg = 1.0 - kr - kb, c = full ? 1.0 : 255.0 / 224.0;
    p.yOffset = full ? 0.0 : 16.0 / 255.0;
    p.yScale = full ? 1.0 : 255.0 / 219.0;
    p.rv = 2.0 * (1.0 - kr) * c;
    p.bu = 2.0 * (1.0 - kb) * c;
    p.gu = -2.0 * (1.0 - kb) * kb / kg * c;
    p.gv = -2.0 * (1.0 - kr) * kr / kg * c;
}

static void copyPlane(std::uint8_t* dst, int dstStride, const std::uint8_t* src, int srcStride, int bytes, int rows)
{
    for (int y = 0; y < rows; ++y)
        std::memcpy(dst + static_cast<std::ptrdiff_t>(y) * dstStride, src + static_cast<std::ptrdiff_t>(y) * srcStride, static_cast<std::size_t>(bytes));
}

int packPicture(const AVFrame* f, bool keepAlpha, SwsPtr& sws, Picture& out)
{
    const AVPixelFormat pf = plainFormat(f->format);
    const AVPixFmtDescriptor* d = av_pix_fmt_desc_get(pf);
    if (!d || f->width <= 0 || f->height <= 0) return AVERROR_INVALIDDATA;
    const int w = f->width, h = f->height, cw = (w + 1) / 2, ch = (h + 1) / 2;
    const bool rgb = (d->flags & (AV_PIX_FMT_FLAG_RGB | AV_PIX_FMT_FLAG_PAL)) != 0;
    const bool alpha = keepAlpha && (d->flags & AV_PIX_FMT_FLAG_ALPHA) && !rgb;
    const bool full = fullRange(f);
    const AVColorSpace space = spaceOf(f);
    PixFmt target = PixFmt::PackedI420;
    if (rgb) target = PixFmt::Rgba;
    else if (alpha) target = PixFmt::PackedI420Alpha;
    else if (pf == AV_PIX_FMT_NV12) target = PixFmt::PackedNv12;
    layoutPicture(out, target, w, h);
    setColours(out, space, full);

    AVFrame view{};
    viewPacked(&view, target, w, h, out.data.data());
    if (pf == AV_PIX_FMT_YUV420P || pf == AV_PIX_FMT_NV12 || pf == AV_PIX_FMT_YUVA420P)
    {
        copyPlane(view.data[0], view.linesize[0], f->data[0], f->linesize[0], w, h);
        if (pf == AV_PIX_FMT_NV12) copyPlane(view.data[1], view.linesize[1], f->data[1], f->linesize[1], cw * 2, ch);
        else
        {
            copyPlane(view.data[1], view.linesize[1], f->data[1], f->linesize[1], cw, ch);
            copyPlane(view.data[2], view.linesize[2], f->data[2], f->linesize[2], cw, ch);
        }
        if (alpha) copyPlane(view.data[3], view.linesize[3], f->data[3], f->linesize[3], w, h);
        return 0;
    }
    SwsContext* s = sws_getCachedContext(sws.release(), w, h, pf, w, h, static_cast<AVPixelFormat>(view.format), SWS_BILINEAR, nullptr, nullptr, nullptr);
    sws.reset(s);
    if (!s) return AVERROR(EINVAL);
    if (!rgb)   // the same colours in, the same out: only the layout and bit depth change
        sws_setColorspaceDetails(s, sws_getCoefficients(space), full, sws_getCoefficients(space), full, 0, 1 << 16, 1 << 16);
    const int r = sws_scale(s, f->data, f->linesize, 0, h, view.data, view.linesize);
    return r < 0 ? r : 0;
}

bool pictureToRgba(const Picture& p, int rotation, int width, int height, std::uint8_t* out)
{
    const bool turned = rotation == 90 || rotation == 270;
    const int w = turned ? height : width, h = turned ? width : height;
    std::vector<std::uint32_t> tmp;
    auto* target = out;
    if (rotation != 0)
    {
        tmp.resize(static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
        target = reinterpret_cast<std::uint8_t*>(tmp.data());
    }

    AVFrame src{};
    viewPacked(&src, p.format, p.width, p.height, p.data.data());
    SwsPtr sws(sws_getContext(p.width, p.height, static_cast<AVPixelFormat>(src.format), w, h, AV_PIX_FMT_RGBA,
        SWS_BILINEAR | SWS_ACCURATE_RND | SWS_FULL_CHR_H_INT, nullptr, nullptr, nullptr));
    if (!sws) return false;
    if (p.format != PixFmt::Rgba)
    {
        const bool full = p.yOffset == 0.0;
        const double kr = 1.0 - p.rv / (full ? 2.0 : 2.0 * 255.0 / 224.0);
        const int space = kr < 0.22 ? AVCOL_SPC_BT709 : kr < 0.28 ? AVCOL_SPC_BT2020_NCL : AVCOL_SPC_SMPTE170M;
        sws_setColorspaceDetails(sws.get(), sws_getCoefficients(space), full, sws_getCoefficients(AVCOL_SPC_BT709), 1, 0, 1 << 16, 1 << 16);
    }
    std::uint8_t* dst[4] = { target, nullptr, nullptr, nullptr };
    const int dstStride[4] = { w * 4, 0, 0, 0 };
    if (sws_scale(sws.get(), src.data, src.linesize, 0, p.height, dst, dstStride) < 0) return false;

    for (int y = 0; rotation != 0 && y < h; ++y)
        for (int x = 0; x < w; ++x)
        {
            int ox, oy;
            if (rotation == 90) { ox = h - 1 - y; oy = x; }
            else if (rotation == 180) { ox = w - 1 - x; oy = h - 1 - y; }
            else { ox = y; oy = w - 1 - x; }
            const std::size_t from = static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x);
            const std::size_t to = static_cast<std::size_t>(oy) * static_cast<std::size_t>(width) + static_cast<std::size_t>(ox);
            std::memcpy(out + to * 4, &tmp[from], 4);
        }
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Background work
// ---------------------------------------------------------------------------------------------------------------------
namespace {
struct Workers
{
    std::mutex m;
    std::condition_variable cv;
    std::deque<std::function<void()>> q;
    std::vector<std::thread> threads;
    std::atomic<bool> abort{ false };
    bool stopping = false;

    void push(std::function<void()> f, unsigned count)
    {
        std::lock_guard<std::mutex> lock(m);
        q.push_back(std::move(f));
        if (threads.size() < count) threads.emplace_back([this] { loop(); });
        cv.notify_one();
    }
    void loop()
    {
        std::unique_lock<std::mutex> lock(m);
        for (;;)
        {
            cv.wait(lock, [this] { return stopping || !q.empty(); });
            if (q.empty()) return;
            auto f = std::move(q.front());
            q.pop_front();
            lock.unlock();
            f();
            f = nullptr;
            lock.lock();
        }
    }
    // Runs what is queued (jobs see abort and answer at once), then joins
    void stop()
    {
        abort = true;
        std::vector<std::thread> t;
        {
            std::lock_guard<std::mutex> lock(m);
            stopping = true;
            t.swap(threads);
            cv.notify_all();
        }
        for (auto& x : t) x.join();
        std::lock_guard<std::mutex> lock(m);
        stopping = false;
        abort = false;
    }
};
// Never destroyed: a static destructor joining threads inside DllMain would hang
Workers& jobs() { static auto* w = new Workers; return *w; }
Workers& disposer() { static auto* w = new Workers; return *w; }
}  // namespace

void runJob(std::function<void(const std::atomic<bool>&)> job)
{
    jobs().push([job = std::move(job)] { job(jobs().abort); }, 2);
}

void disposeLater(std::function<void()> work) { disposer().push(std::move(work), 1); }

void stopJobs()
{
    jobs().stop();
    disposer().stop();
}

}  // namespace gmff
