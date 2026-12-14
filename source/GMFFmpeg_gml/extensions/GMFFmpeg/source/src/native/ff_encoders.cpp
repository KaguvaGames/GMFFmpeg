// Which encoder a recorder uses, and whether its options fit the file type.
#include "ff_recorder.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <map>

namespace gmff {

std::vector<Candidate> candidates(VCodec codec, Hw hw, bool realtime, bool alpha)
{
    std::vector<Candidate> r;
    const bool software = hw != Hw::Only;
#if defined(__APPLE__)
    const char* rt = realtime ? "1" : "0";
    const auto vt = [&](const char* name)
    {
        if (hw != Hw::Off) r.push_back({ name, true, { { "realtime", rt } }, AV_PIX_FMT_NV12 });
        if (software) r.push_back({ name, false, { { "require_sw", "1" }, { "realtime", rt } }, AV_PIX_FMT_NV12 });
    };
    if (codec == VCodec::H264) vt("h264_videotoolbox");
    if (codec == VCodec::HEVC) vt("hevc_videotoolbox");
#elif defined(__ANDROID__)
    const auto mc = [&](const char* name) { if (hw != Hw::Off) r.push_back({ name, true, { { "ndk_codec", "1" } }, AV_PIX_FMT_NV12 }); };
    if (codec == VCodec::H264) mc("h264_mediacodec");
    if (codec == VCodec::HEVC) mc("hevc_mediacodec");
    if (codec == VCodec::AV1) mc("av1_mediacodec");
#else
    const auto nvenc = [&](const char* name)
    {
        if (hw != Hw::Off) r.push_back({ name, true, { { "preset", realtime ? "p4" : "p6" }, { "tune", realtime ? "ll" : "hq" }, { "rc", "vbr" } }, AV_PIX_FMT_NV12 });
    };
    if (codec == VCodec::H264) nvenc("h264_nvenc");
    if (codec == VCodec::HEVC) nvenc("hevc_nvenc");
    if (codec == VCodec::AV1) nvenc("av1_nvenc");
#if defined(_WIN32)
    const auto mf = [&](const char* name, bool soft)   // Media Foundation: the system's encoders
    {
        if (hw != Hw::Off) r.push_back({ name, true, { { "hw_encoding", "1" } }, AV_PIX_FMT_NV12 });
        if (software && soft) r.push_back({ name, false, { { "hw_encoding", "0" } }, AV_PIX_FMT_NV12 });
    };
    if (codec == VCodec::H264) mf("h264_mf", true);
    if (codec == VCodec::HEVC) mf("hevc_mf", false);
    if (codec == VCodec::AV1) mf("av1_mf", false);
#endif
#endif
    if (!software) return r;
    const AVPixelFormat yuv = alpha ? AV_PIX_FMT_YUVA420P : AV_PIX_FMT_YUV420P;
    const char *deadline = realtime ? "realtime" : "good", *speed = realtime ? "8" : "4";
    if (codec == VCodec::VP9)
        r.push_back({ "libvpx-vp9", false, { { "deadline", deadline }, { "cpu-used", speed }, { "row-mt", "1" }, { "tile-columns", "2" }, { "lag-in-frames", "0" }, { "auto-alt-ref", "0" } }, yuv });
    if (codec == VCodec::VP8)
        r.push_back({ "libvpx", false, { { "deadline", deadline }, { "cpu-used", speed }, { "lag-in-frames", "0" }, { "auto-alt-ref", "0" } }, yuv });
    if (codec == VCodec::MPEG4) r.push_back({ "mpeg4", false, {}, AV_PIX_FMT_YUV420P });
    if (codec == VCodec::MJPEG) r.push_back({ "mjpeg", false, {}, AV_PIX_FMT_YUVJ420P });
    return r;
}

AVRational rateOf(double fps)
{
    const double whole = std::round(fps);
    if (std::fabs(fps - whole) < 1e-4) return { static_cast<int>(whole), 1 };
    if (std::fabs(fps - whole * 1000.0 / 1001.0) < 0.002) return { static_cast<int>(whole) * 1000, 1001 };   // 29.97, 59.94
    return av_d2q(fps, 60000);
}

static std::int64_t defaultBitrate(VCodec codec, int w, int h, double fps)
{
    double bits = 0.14;
    if (codec == VCodec::VP9 || codec == VCodec::HEVC || codec == VCodec::AV1) bits = 0.09;
    if (codec == VCodec::MPEG4) bits = 0.25;
    if (codec == VCodec::MJPEG) bits = 1.0;
    return std::clamp<std::int64_t>(static_cast<std::int64_t>(w * static_cast<double>(h) * fps * bits), 300000, 80000000);
}

static CodecPtr openOne(const Candidate& c, const RecorderConfig& cfg, VCodec codec, bool globalHeader, int& err)
{
    err = AVERROR_ENCODER_NOT_FOUND;
    const AVCodec* enc = avcodec_find_encoder_by_name(c.name);
    if (!enc) return nullptr;
    CodecPtr ctx(avcodec_alloc_context3(enc));
    if (!ctx) { err = AVERROR(ENOMEM); return nullptr; }
    const AVRational fr = rateOf(cfg.fps);
    ctx->width = cfg.width;
    ctx->height = cfg.height;
    ctx->framerate = fr;
    ctx->time_base = av_inv_q(fr);
    ctx->pix_fmt = c.format;
    ctx->sample_aspect_ratio = { 1, 1 };
    ctx->bit_rate = cfg.videoBitrate > 0 ? cfg.videoBitrate : defaultBitrate(codec, cfg.width, cfg.height, cfg.fps);
    ctx->gop_size = cfg.keyframes > 0 ? cfg.keyframes : std::max(1, static_cast<int>(std::lround(cfg.fps * 2)));
    ctx->max_b_frames = 0;
    ctx->color_range = c.format == AV_PIX_FMT_YUVJ420P ? AVCOL_RANGE_JPEG : AVCOL_RANGE_MPEG;
    ctx->colorspace = AVCOL_SPC_BT709;
    ctx->color_primaries = AVCOL_PRI_BT709;
    ctx->color_trc = AVCOL_TRC_BT709;
    ctx->chroma_sample_location = AVCHROMA_LOC_LEFT;
    ctx->thread_count = c.hardware ? 1 : std::clamp(static_cast<int>(std::thread::hardware_concurrency()) - 2, 1, 8);
    if (globalHeader) ctx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
    if (codec == VCodec::MJPEG && cfg.videoBitrate <= 0)
    {
        ctx->flags |= AV_CODEC_FLAG_QSCALE;
        ctx->global_quality = FF_QP2LAMBDA * 3;
    }
    AVDictionary* opts = nullptr;
    for (const auto& o : c.options) av_dict_set(&opts, o.first, o.second, 0);
    err = avcodec_open2(ctx.get(), enc, &opts);
    av_dict_free(&opts);
    if (err < 0) return nullptr;
    return ctx;
}

CodecPtr openCandidate(const Candidate& c, const RecorderConfig& cfg, VCodec codec, bool globalHeader, int& err)
{
#if defined(__ANDROID__)
    if (globalHeader)
    {
        // For the headers FFmpeg encodes a trial picture and flushes; Android's own H.264 encoder gives nothing more
        // after that. So one encoder makes the headers and a second one the pictures.
        std::vector<std::uint8_t> head;
        {
            const CodecPtr trial = openOne(c, cfg, codec, true, err);
            if (!trial) return nullptr;
            head.assign(trial->extradata, trial->extradata + trial->extradata_size);
        }
        CodecPtr ctx = openOne(c, cfg, codec, false, err);
        if (ctx && !head.empty() && !ctx->extradata)
        {
            ctx->extradata = static_cast<std::uint8_t*>(av_mallocz(head.size() + AV_INPUT_BUFFER_PADDING_SIZE));
            if (!ctx->extradata) { err = AVERROR(ENOMEM); return nullptr; }
            std::copy(head.begin(), head.end(), ctx->extradata);
            ctx->extradata_size = static_cast<int>(head.size());
        }
        return ctx;
    }
#endif
    return openOne(c, cfg, codec, globalHeader, err);
}

bool encoderWorks(const Candidate& c, VCodec codec)
{
    static std::mutex m;
    static std::map<std::string, bool> known;
    std::lock_guard<std::mutex> lock(m);
    const std::string key = std::string(c.name) + (c.hardware ? "+" : "-");
    const auto it = known.find(key);
    if (it != known.end()) return it->second;
    RecorderConfig cfg;
    cfg.width = 640;
    cfg.height = 360;
    int err = 0;
    bool ok = false;
    // The system's encoders may open and still refuse to work: one picture has to come out
    if (const CodecPtr ctx = openCandidate(c, cfg, codec, false, err))
    {
        const FramePtr f(av_frame_alloc());
        f->format = ctx->pix_fmt;
        f->width = cfg.width;
        f->height = cfg.height;
        f->pts = 0;
        if (av_frame_get_buffer(f.get(), 0) >= 0)
        {
            const std::ptrdiff_t lines[4] = { f->linesize[0], f->linesize[1], f->linesize[2], f->linesize[3] };
            av_image_fill_black(f->data, lines, ctx->pix_fmt, AVCOL_RANGE_MPEG, f->width, f->height);
            const PacketPtr p(av_packet_alloc());
            ok = avcodec_send_frame(ctx.get(), f.get()) >= 0 && avcodec_send_frame(ctx.get(), nullptr) >= 0
                && avcodec_receive_packet(ctx.get(), p.get()) >= 0;
        }
    }
    known[key] = ok;
    return ok;
}

std::string findVideoEncoder(VCodec codec, Hw hardware)
{
    if (codec == VCodec::None) return {};
    if (codec == VCodec::GIF) return hardware == Hw::Only ? "" : "gif";
    if (codec == VCodec::Auto)
    {
        const std::string h = findVideoEncoder(VCodec::H264, hardware);
        return !h.empty() ? h : findVideoEncoder(VCodec::MPEG4, hardware);
    }
    for (const auto& c : candidates(codec, hardware, true, false))
        if (encoderWorks(c, codec)) return c.name;
    return {};
}

AVCodecID codecIdOf(VCodec c)
{
    switch (c)
    {
        case VCodec::H264: return AV_CODEC_ID_H264;
        case VCodec::HEVC: return AV_CODEC_ID_HEVC;
        case VCodec::AV1: return AV_CODEC_ID_AV1;
        case VCodec::VP9: return AV_CODEC_ID_VP9;
        case VCodec::VP8: return AV_CODEC_ID_VP8;
        case VCodec::MPEG4: return AV_CODEC_ID_MPEG4;
        case VCodec::MJPEG: return AV_CODEC_ID_MJPEG;
        case VCodec::GIF: return AV_CODEC_ID_GIF;
        default: return AV_CODEC_ID_NONE;
    }
}

const char* audioEncoderName(ACodec c)
{
    switch (c)
    {
        case ACodec::AAC: return "aac";
        case ACodec::Opus: return "libopus";
        case ACodec::FLAC: return "flac";
        case ACodec::PCM: return "pcm_s16le";
        default: return "";
    }
}

static std::string extensionOf(const std::string& path)
{
    const auto dot = path.find_last_of("./\\");
    if (dot == std::string::npos || path[dot] != '.') return {};
    std::string e = path.substr(dot + 1);
    for (auto& ch : e) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
    return e;
}

const char* muxerForPath(const std::string& path)
{
    static const std::map<std::string, const char*> all = { { "mp4", "mp4" }, { "m4v", "mp4" }, { "mov", "mov" }, { "mkv", "matroska" }, { "webm", "webm" },
        { "gif", "gif" }, { "m4a", "ipod" }, { "ogg", "ogg" }, { "opus", "opus" }, { "wav", "wav" }, { "flac", "flac" }, { "aac", "adts" } };
    const auto it = all.find(extensionOf(path));
    return it == all.end() ? nullptr : it->second;
}

SwrPtr makeSwr(int inRate, int inChannels, AVSampleFormat inFormat, int outRate, int outChannels, AVSampleFormat outFormat)
{
    AVChannelLayout in{}, out{};
    av_channel_layout_default(&in, inChannels);
    av_channel_layout_default(&out, outChannels);
    SwrContext* s = nullptr;
    const int r = swr_alloc_set_opts2(&s, &out, outFormat, outRate, &in, inFormat, inRate, 0, nullptr);
    SwrPtr p(s);
    if (r < 0 || swr_init(s) < 0) return nullptr;
    return p;
}

static bool holds(const char* muxer, AVCodecID id)
{
    const AVOutputFormat* of = av_guess_format(muxer, nullptr, nullptr);
    return !of || avformat_query_codec(of, id, FF_COMPLIANCE_NORMAL) != 0;
}

Err prepareRecorder(RecorderConfig& c, std::string& message)
{
    const auto no = [&](Err e, const std::string& m) { message = m; return e; };
    const std::string ext = extensionOf(c.path);
    const char* muxer = muxerForPath(c.path);
    if (!muxer) return no(Err::UnsupportedFormat, "Unknown file type ." + ext + " (mp4, mov, mkv, webm, gif, m4a, ogg, opus, wav, flac, aac)");
    const bool soundFile = ext == "m4a" || ext == "ogg" || ext == "opus" || ext == "wav" || ext == "flac" || ext == "aac";
    const bool webm = ext == "webm", gif = ext == "gif";

    if (c.width == 0 && c.height == 0) c.videoCodec = VCodec::None;
    if (soundFile && c.videoCodec != VCodec::None && c.videoCodec != VCodec::Auto) return no(Err::InvalidArgument, "." + ext + " files hold sound only");
    if (soundFile) c.videoCodec = VCodec::None;
    if (c.videoCodec != VCodec::None)
    {
        if (c.width < 2 || c.height < 2 || c.width > 16384 || c.height > 16384) return no(Err::InvalidArgument, "The size has to be 2 x 2 to 16384 x 16384");
        if (!(c.fps >= 0.1 && c.fps <= 240)) return no(Err::InvalidArgument, "frame_rate has to be 0.1 to 240");
        if (gif && c.videoCodec != VCodec::Auto && c.videoCodec != VCodec::GIF) return no(Err::InvalidArgument, ".gif files need FFmpegVideoCodec.GIF (or Auto)");
        if (!gif && c.videoCodec == VCodec::GIF) return no(Err::InvalidArgument, "FFmpegVideoCodec.GIF needs a .gif file");
        if (gif) c.videoCodec = VCodec::GIF;
        if (c.alpha && !gif)
        {
            if (!webm && ext != "mkv") return no(Err::InvalidArgument, "Transparency needs .webm, .mkv or .gif");
            if (c.videoCodec == VCodec::Auto) c.videoCodec = VCodec::VP9;
            if (c.videoCodec != VCodec::VP8 && c.videoCodec != VCodec::VP9) return no(Err::InvalidArgument, "Transparency needs VP8, VP9 or GIF");
        }
        if (webm && c.videoCodec == VCodec::Auto) c.videoCodec = VCodec::VP9;
        if (!gif) { c.width &= ~1; c.height &= ~1; }
        if (c.videoCodec != VCodec::Auto && !holds(muxer, codecIdOf(c.videoCodec)))
            return no(Err::InvalidArgument, "." + ext + " files cannot hold " + avcodec_get_name(codecIdOf(c.videoCodec)) + " pictures");
    }
    if (gif) c.audioCodec = ACodec::None;
    if (soundFile && c.audioCodec == ACodec::None) c.audioCodec = ACodec::Auto;
    if (c.videoCodec == VCodec::None && c.audioCodec == ACodec::None) return no(Err::InvalidArgument, "Neither pictures nor sound to record");
    if (c.audioCodec == ACodec::Auto)
        c.audioCodec = webm || ext == "ogg" || ext == "opus" ? ACodec::Opus : ext == "wav" ? ACodec::PCM : ext == "flac" ? ACodec::FLAC : ACodec::AAC;
    if (c.audioCodec != ACodec::None)
    {
        if (c.channels < 1 || c.channels > 2) return no(Err::InvalidArgument, "channels has to be 1 or 2");
        if (c.sampleRate < 8000 || c.sampleRate > 96000) return no(Err::InvalidArgument, "sample_rate has to be 8000 to 96000");
        const AVCodec* enc = avcodec_find_encoder_by_name(audioEncoderName(c.audioCodec));
        if (!enc) return no(Err::EncoderUnavailable, "This build has no encoder for that sound codec");
        if (!holds(muxer, enc->id)) return no(Err::InvalidArgument, "." + ext + " files cannot hold " + avcodec_get_name(enc->id) + " sound");
        // The nearest rate the codec knows that is not below what was asked for
        const void* list = nullptr;
        int n = 0;
        if (avcodec_get_supported_config(nullptr, enc, AV_CODEC_CONFIG_SAMPLE_RATE, 0, &list, &n) >= 0 && list && n > 0)
        {
            const int* rates = static_cast<const int*>(list);
            int best = 0;
            for (int i = 0; i < n; ++i)
                if (rates[i] >= c.sampleRate && (best == 0 || rates[i] < best)) best = rates[i];
            c.sampleRate = best ? best : 48000;
        }
    }
#if !defined(_WIN32)
    if (c.capture == gm_enums::FFmpegAudioCapture::Game)
        return no(Err::Unsupported, "Capturing the game's own sound works on Windows only: call ffmpeg_recorder_mix_audio where the game plays a sound");
#endif
    c.queue = std::clamp(c.queue, 2, 240);
    return Err::Ok;
}

}  // namespace gmff
