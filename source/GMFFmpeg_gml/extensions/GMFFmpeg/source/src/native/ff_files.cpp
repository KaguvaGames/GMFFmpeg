// Reading whole files in the background: pictures at a time, sound tracks.
#include "ff_files.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gmff {

static constexpr double kTimeout = 15;

// Decodes one stream and hands every frame to use(frame, seconds) until it says stop
template <class Use>
static int decodeStream(Input& in, int index, AVCodecContext* dec, const std::atomic<bool>& abort, Use&& use)
{
    const PacketPtr pkt(av_packet_alloc());
    const FramePtr frame(av_frame_alloc());
    const double tb = av_q2d(in.fmt()->streams[index]->time_base), start = in.startTime();
    bool more = true;
    const auto receive = [&]()
    {
        while (more && avcodec_receive_frame(dec, frame.get()) >= 0)
        {
            const double t = frame->best_effort_timestamp != AV_NOPTS_VALUE ? static_cast<double>(frame->best_effort_timestamp) * tb - start : -1.0;
            more = use(frame.get(), t);
            av_frame_unref(frame.get());
        }
    };
    int r = 0;
    while (more && !abort)
    {
        r = in.read(pkt.get());
        if (r == AVERROR(EAGAIN)) continue;
        if (r < 0) break;
        if (pkt->stream_index == index && avcodec_send_packet(dec, pkt.get()) == AVERROR(EAGAIN))
        {
            receive();
            avcodec_send_packet(dec, pkt.get());
        }
        av_packet_unref(pkt.get());
        receive();
    }
    if (more && !abort) { avcodec_send_packet(dec, nullptr); receive(); }
    if (abort) return AVERROR_EXIT;
    return r == AVERROR_EOF ? 0 : std::min(r, 0);
}

Err readThumbnail(const std::string& path, double seconds, int maxW, int maxH, const std::atomic<bool>& abort, Image& out, std::string& message)
{
    Input in;
    if (const Err e = in.open(path, message, &abort, kTimeout); e != Err::Ok) return e;
    int index = in.videoStream();
    const bool cover = index < 0;
    if (cover) index = in.coverStream();
    if (index < 0) { message = "The file has no pictures"; return Err::NoVideo; }
    AVFormatContext* f = in.fmt();
    AVStream* st = f->streams[index];
    int err = 0;
    const CodecPtr dec = openDecoder(st, softwareDecoder(st), nullptr, nullptr, err);
    if (!dec) { message = "No decoder for the pictures: " + avText(err); return Err::UnsupportedFormat; }

    const FramePtr best(av_frame_alloc());
    double bestTime = 0;
    if (cover)
    {
        // Cover art is one packet stored with the stream
        avcodec_send_packet(dec.get(), &st->attached_pic);
        avcodec_send_packet(dec.get(), nullptr);
        err = avcodec_receive_frame(dec.get(), best.get());
    }
    else
    {
        for (unsigned i = 0; i < f->nb_streams; ++i) f->streams[i]->discard = static_cast<int>(i) == index ? AVDISCARD_DEFAULT : AVDISCARD_ALL;
        double want = std::max(0.0, seconds);
        if (in.duration() > 0) want = std::min(want, in.duration());
        if (want > 0 && in.seek(want) < 0) { std::string ignored; if (in.reopen(ignored) != Err::Ok) { message = ignored; return Err::OpenFailed; } }
        // The last picture that starts at or before the time (the first one when there is none)
        err = decodeStream(in, index, dec.get(), abort, [&](AVFrame* frame, double t)
        {
            if (best->width > 0 && t > want + 1e-4) return false;
            av_frame_unref(best.get());
            av_frame_ref(best.get(), frame);
            bestTime = std::max(0.0, t);
            return t < want - 1e-4 || t < 0;
        });
    }
    if (abort) { message = "Cancelled"; return Err::Cancelled; }
    if (best->width <= 0) { message = "No picture could be decoded" + (err < 0 ? ": " + avText(err) : std::string()); return Err::DecodeFailed; }

    SwsPtr sws;
    Picture p;
    err = packPicture(best.get(), streamHasAlpha(st), sws, p);
    if (err < 0) { message = "The picture could not be converted: " + avText(err); return Err::DecodeFailed; }
    const int rotation = rotationOf(st);
    double w = best->width, h = best->height;
    const AVRational sar = av_guess_sample_aspect_ratio(in.fmt(), st, best.get());
    if (sar.num > 0 && sar.den > 0) w *= av_q2d(sar);
    if (rotation == 90 || rotation == 270) std::swap(w, h);
    double scale = 1;
    if (maxW > 0) scale = std::min(scale, maxW / w);
    if (maxH > 0) scale = std::min(scale, maxH / h);
    out.width = std::clamp(static_cast<int>(std::lround(w * scale)), 1, 16384);
    out.height = std::clamp(static_cast<int>(std::lround(h * scale)), 1, 16384);
    out.time = bestTime;
    out.data.resize(static_cast<std::size_t>(out.width) * static_cast<std::size_t>(out.height) * 4);
    if (!pictureToRgba(p, rotation, out.width, out.height, out.data.data())) { message = "The picture could not be converted"; return Err::DecodeFailed; }
    return Err::Ok;
}

Err readClip(const std::string& path, int rate, int channels, const std::atomic<bool>& abort, Clip& out, std::string& message)
{
    Input in;
    if (const Err e = in.open(path, message, &abort, kTimeout); e != Err::Ok) return e;
    const int index = in.defaultAudioStream();
    if (index < 0) { message = "The file has no sound"; return Err::NoAudio; }
    AVFormatContext* f = in.fmt();
    AVStream* st = f->streams[index];
    for (unsigned i = 0; i < f->nb_streams; ++i) f->streams[i]->discard = static_cast<int>(i) == index ? AVDISCARD_DEFAULT : AVDISCARD_ALL;
    int err = 0;
    const CodecPtr dec = openDecoder(st, avcodec_find_decoder(st->codecpar->codec_id), nullptr, nullptr, err);
    if (!dec) { message = "No decoder for the sound: " + avText(err); return Err::UnsupportedFormat; }
    out.rate = rate > 0 ? rate : std::min(st->codecpar->sample_rate, 48000);
    out.channels = channels > 0 ? channels : std::clamp(st->codecpar->ch_layout.nb_channels, 1, 2);

    SwrPtr swr;
    int inRate = 0, inChannels = 0, inFormat = -1;
    bool full = false, broken = false;
    const auto bytesPerFrame = static_cast<std::size_t>(out.channels) * 2;
    const auto pull = [&](const std::uint8_t** data, int n)
    {
        const int room = swr_get_out_samples(swr.get(), n);
        if (room <= 0) return 0;
        const std::size_t at = out.data.size();
        out.data.resize(at + static_cast<std::size_t>(room) * bytesPerFrame);
        std::uint8_t* dst = out.data.data() + at;
        const int got = swr_convert(swr.get(), &dst, room, data, n);
        out.data.resize(at + static_cast<std::size_t>(std::max(0, got)) * bytesPerFrame);
        return got;
    };
    const auto flush = [&]() { for (int i = 0; swr && i < 16 && pull(nullptr, 0) > 0; ++i) {} swr.reset(); };
    err = decodeStream(in, index, dec.get(), abort, [&](AVFrame* frame, double)
    {
        if (!swr || frame->sample_rate != inRate || frame->ch_layout.nb_channels != inChannels || frame->format != inFormat)
        {
            flush();
            inRate = frame->sample_rate;
            inChannels = frame->ch_layout.nb_channels;
            inFormat = frame->format;
            AVChannelLayout from{}, to{};
            if (frame->ch_layout.order == AV_CHANNEL_ORDER_UNSPEC) av_channel_layout_default(&from, inChannels);
            else av_channel_layout_copy(&from, &frame->ch_layout);
            av_channel_layout_default(&to, out.channels);
            SwrContext* s = nullptr;
            const int r = swr_alloc_set_opts2(&s, &to, AV_SAMPLE_FMT_S16, out.rate, &from, static_cast<AVSampleFormat>(inFormat), inRate, 0, nullptr);
            av_channel_layout_uninit(&from);
            swr.reset(s);
            if (r < 0 || swr_init(s) < 0) { swr.reset(); broken = true; return false; }
        }
        pull(const_cast<const std::uint8_t**>(frame->extended_data), frame->nb_samples);
        full = out.data.size() > 1024u * 1024u * 1024u;
        return !full;
    });
    if (abort) { message = "Cancelled"; return Err::Cancelled; }
    flush();
    if (broken) { message = "That sound layout cannot be converted"; return Err::UnsupportedFormat; }
    if (full) { message = "The sound is too long (over 1 GB as samples): play it with a player instead"; return Err::InvalidArgument; }
    if (out.data.empty()) { message = "No sound could be decoded" + (err < 0 ? ": " + avText(err) : std::string()); return Err::DecodeFailed; }
    return Err::Ok;
}

}  // namespace gmff
