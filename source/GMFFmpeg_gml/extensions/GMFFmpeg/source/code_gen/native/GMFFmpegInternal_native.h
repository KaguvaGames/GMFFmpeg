// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class FFmpegError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        NotFound = -3,
        OpenFailed = -4,
        UnsupportedFormat = -5,
        DecodeFailed = -6,
        EncoderUnavailable = -7,
        EncodeFailed = -8,
        WriteFailed = -9,
        NotReady = -10,
        Busy = -11,
        BufferTooSmall = -12,
        NoVideo = -13,
        NoAudio = -14,
        NotSeekable = -15,
        Cancelled = -16,
        AudioDeviceFailed = -17,
        Unsupported = -18,
        Network = -19
    };

    enum class FFmpegPlayerState : std::int32_t
    {
        Closed = 0,
        Opening = 1,
        Paused = 2,
        Playing = 3,
        Buffering = 4,
        Ended = 5,
        Failed = 6
    };

    enum class FFmpegPlayerEventType : std::int32_t
    {
        Opened = 0,
        Ended = 1,
        Looped = 2,
        Seeked = 3,
        BufferingStart = 4,
        BufferingEnd = 5,
        Error = 6
    };

    enum class FFmpegRecorderEventType : std::int32_t
    {
        Started = 0,
        Finished = 1,
        Cancelled = 2,
        Error = 3
    };

    enum class FFmpegHardware : std::int32_t
    {
        Auto = 0,
        Off = 1,
        Only = 2
    };

    enum class FFmpegVideoCodec : std::int32_t
    {
        Auto = 0,
        None = 1,
        H264 = 2,
        HEVC = 3,
        AV1 = 4,
        VP9 = 5,
        VP8 = 6,
        MPEG4 = 7,
        MJPEG = 8,
        GIF = 9
    };

    enum class FFmpegAudioCodec : std::int32_t
    {
        Auto = 0,
        None = 1,
        AAC = 2,
        Opus = 3,
        FLAC = 4,
        PCM = 5
    };

    enum class FFmpegAudioCapture : std::int32_t
    {
        None = 0,
        Game = 1,
        Microphone = 2
    };

    enum class FFmpegPixelFormat : std::int32_t
    {
        Rgba = 0,
        PackedI420 = 1,
        PackedNv12 = 2,
        PackedI420Alpha = 3
    };

    enum class FFmpegSampleFormat : std::int32_t
    {
        S16 = 0,
        F32 = 1
    };

}


namespace gm_structs
{
    struct FFmpegTag;
    struct FFmpegChapter;
    struct FFmpegAudioTrack;
    struct FFmpegPlayerOptions;
    struct FFmpegFrameInfo;
    struct FFmpegPlayerStats;
    struct FFmpegRecorderOptions;
    struct FFmpegRecorderEvent;
    struct FFmpegRecorderStats;
    struct FFmpegThumbnailResult;
    struct FFmpegAudioClipResult;
    struct FFmpegMediaInfo;
    struct FFmpegPlayerEvent;
    struct FFmpegProbeResult;

    struct FFmpegTag
    {
        std::string key;
        std::string text;
    };

    struct FFmpegChapter
    {
        std::string title;
        double start_time;
        double end_time;
    };

    struct FFmpegAudioTrack
    {
        std::string codec;
        std::int32_t sample_rate;
        std::int32_t channels;
        std::int32_t bit_rate;
        std::string language;
        std::string title;
    };

    struct FFmpegPlayerOptions
    {
        std::optional<bool> autoplay;
        std::optional<bool> loop;
        std::optional<double> volume;
        std::optional<double> playback_rate;
        std::optional<double> start_time;
        std::optional<gm_enums::FFmpegHardware> hardware;
        std::optional<bool> video;
        std::optional<bool> audio;
        std::optional<std::int32_t> audio_track;
        std::optional<std::int32_t> buffer_frames;
        std::optional<double> network_timeout;
        std::optional<std::string> http_headers;
    };

    struct FFmpegFrameInfo
    {
        gm_enums::FFmpegPixelFormat pixel_format;
        std::int32_t width;
        std::int32_t height;
        std::int32_t packed_width;
        std::int32_t packed_height;
        std::int32_t bytes;
        std::int32_t rotation;
        double time;
        std::int32_t serial;
        double y_offset;
        double y_scale;
        double r_v;
        double g_u;
        double g_v;
        double b_u;
    };

    struct FFmpegPlayerStats
    {
        std::string video_decoder;
        std::string audio_decoder;
        std::string hardware;
        std::int32_t frames_decoded;
        std::int32_t frames_shown;
        std::int32_t frames_dropped;
        std::int32_t frames_queued;
        double audio_queued;
        std::int32_t audio_underruns;
        double sync_offset;
        double decode_ms;
    };

    struct FFmpegRecorderOptions
    {
        std::optional<double> frame_rate;
        std::optional<gm_enums::FFmpegVideoCodec> video_codec;
        std::optional<std::int32_t> video_bitrate;
        std::optional<std::int32_t> keyframe_interval;
        std::optional<gm_enums::FFmpegHardware> hardware;
        std::optional<bool> alpha;
        std::optional<gm_enums::FFmpegAudioCodec> audio_codec;
        std::optional<bool> audio;
        std::optional<gm_enums::FFmpegAudioCapture> audio_capture;
        std::optional<std::int32_t> audio_bitrate;
        std::optional<std::int32_t> sample_rate;
        std::optional<std::int32_t> channels;
        std::optional<bool> realtime;
        std::optional<std::int32_t> queue_frames;
        std::optional<std::string> title;
        std::optional<bool> gif_local_palettes;
    };

    struct FFmpegRecorderEvent
    {
        std::int32_t recorder;
        gm_enums::FFmpegRecorderEventType type;
        std::int32_t error;
        std::string message;
        std::string path;
        std::string video_encoder;
        std::string audio_encoder;
        bool hardware;
        std::int32_t frames;
        double duration;
        double bytes;
    };

    struct FFmpegRecorderStats
    {
        double time;
        std::int32_t frames;
        std::int32_t frames_queued;
        std::int32_t frames_dropped;
        double bytes;
        double encode_ms;
    };

    struct FFmpegThumbnailResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::string path;
        std::int32_t image;
        std::int32_t width;
        std::int32_t height;
        double time;
    };

    struct FFmpegAudioClipResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::string path;
        std::int32_t clip;
        std::int32_t sample_rate;
        std::int32_t channels;
        std::int32_t bytes;
        double duration;
    };

    struct FFmpegMediaInfo
    {
        std::string format;
        double duration;
        std::int32_t bit_rate;
        bool seekable;
        bool has_video;
        bool has_audio;
        std::int32_t width;
        std::int32_t height;
        std::int32_t coded_width;
        std::int32_t coded_height;
        std::int32_t rotation;
        double frame_rate;
        std::string video_codec;
        std::string video_profile;
        std::int32_t video_bit_rate;
        std::string pixel_format;
        std::int32_t bit_depth;
        bool has_alpha;
        bool is_hdr;
        std::vector<gm_structs::FFmpegAudioTrack> audio_tracks;
        std::vector<gm_structs::FFmpegTag> tags;
        std::vector<gm_structs::FFmpegChapter> chapters;
    };

    struct FFmpegPlayerEvent
    {
        std::int32_t player;
        gm_enums::FFmpegPlayerEventType type;
        std::int32_t error;
        std::string message;
        double position;
        std::optional<gm_structs::FFmpegMediaInfo> info;
    };

    struct FFmpegProbeResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::string path;
        std::optional<gm_structs::FFmpegMediaInfo> info;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::FFmpegTag>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegTag& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.key);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::FFmpegTag readValue<gm_structs::FFmpegTag>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegTag obj;
        obj.key = gm::wire::codec::readValue<std::string>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegChapter>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegChapter& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.title);
        gm::wire::codec::writeValue(_buf, obj.start_time);
        gm::wire::codec::writeValue(_buf, obj.end_time);
    }

    template<>
    inline gm_structs::FFmpegChapter readValue<gm_structs::FFmpegChapter>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegChapter obj;
        obj.title = gm::wire::codec::readValue<std::string>(_buf);
        obj.start_time = gm::wire::codec::readValue<double>(_buf);
        obj.end_time = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegAudioTrack>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegAudioTrack& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.codec);
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.bit_rate);
        gm::wire::codec::writeValue(_buf, obj.language);
        gm::wire::codec::writeValue(_buf, obj.title);
    }

    template<>
    inline gm_structs::FFmpegAudioTrack readValue<gm_structs::FFmpegAudioTrack>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegAudioTrack obj;
        obj.codec = gm::wire::codec::readValue<std::string>(_buf);
        obj.sample_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.channels = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bit_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.language = gm::wire::codec::readValue<std::string>(_buf);
        obj.title = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegPlayerOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegPlayerOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.autoplay);
        gm::wire::codec::writeValue(_buf, obj.loop);
        gm::wire::codec::writeValue(_buf, obj.volume);
        gm::wire::codec::writeValue(_buf, obj.playback_rate);
        gm::wire::codec::writeValue(_buf, obj.start_time);
        gm::wire::codec::writeValue(_buf, obj.hardware);
        gm::wire::codec::writeValue(_buf, obj.video);
        gm::wire::codec::writeValue(_buf, obj.audio);
        gm::wire::codec::writeValue(_buf, obj.audio_track);
        gm::wire::codec::writeValue(_buf, obj.buffer_frames);
        gm::wire::codec::writeValue(_buf, obj.network_timeout);
        gm::wire::codec::writeValue(_buf, obj.http_headers);
    }

    template<>
    inline gm_structs::FFmpegPlayerOptions readValue<gm_structs::FFmpegPlayerOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegPlayerOptions obj;
        obj.autoplay = gm::wire::codec::readOptional<bool>(_buf);
        obj.loop = gm::wire::codec::readOptional<bool>(_buf);
        obj.volume = gm::wire::codec::readOptional<double>(_buf);
        obj.playback_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.start_time = gm::wire::codec::readOptional<double>(_buf);
        obj.hardware = gm::wire::codec::readOptional<gm_enums::FFmpegHardware>(_buf);
        obj.video = gm::wire::codec::readOptional<bool>(_buf);
        obj.audio = gm::wire::codec::readOptional<bool>(_buf);
        obj.audio_track = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.buffer_frames = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.network_timeout = gm::wire::codec::readOptional<double>(_buf);
        obj.http_headers = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegFrameInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegFrameInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.pixel_format);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.packed_width);
        gm::wire::codec::writeValue(_buf, obj.packed_height);
        gm::wire::codec::writeValue(_buf, obj.bytes);
        gm::wire::codec::writeValue(_buf, obj.rotation);
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.serial);
        gm::wire::codec::writeValue(_buf, obj.y_offset);
        gm::wire::codec::writeValue(_buf, obj.y_scale);
        gm::wire::codec::writeValue(_buf, obj.r_v);
        gm::wire::codec::writeValue(_buf, obj.g_u);
        gm::wire::codec::writeValue(_buf, obj.g_v);
        gm::wire::codec::writeValue(_buf, obj.b_u);
    }

    template<>
    inline gm_structs::FFmpegFrameInfo readValue<gm_structs::FFmpegFrameInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegFrameInfo obj;
        obj.pixel_format = gm::wire::codec::readValue<gm_enums::FFmpegPixelFormat>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.packed_width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.packed_height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rotation = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.serial = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.y_offset = gm::wire::codec::readValue<double>(_buf);
        obj.y_scale = gm::wire::codec::readValue<double>(_buf);
        obj.r_v = gm::wire::codec::readValue<double>(_buf);
        obj.g_u = gm::wire::codec::readValue<double>(_buf);
        obj.g_v = gm::wire::codec::readValue<double>(_buf);
        obj.b_u = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegPlayerStats>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegPlayerStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.video_decoder);
        gm::wire::codec::writeValue(_buf, obj.audio_decoder);
        gm::wire::codec::writeValue(_buf, obj.hardware);
        gm::wire::codec::writeValue(_buf, obj.frames_decoded);
        gm::wire::codec::writeValue(_buf, obj.frames_shown);
        gm::wire::codec::writeValue(_buf, obj.frames_dropped);
        gm::wire::codec::writeValue(_buf, obj.frames_queued);
        gm::wire::codec::writeValue(_buf, obj.audio_queued);
        gm::wire::codec::writeValue(_buf, obj.audio_underruns);
        gm::wire::codec::writeValue(_buf, obj.sync_offset);
        gm::wire::codec::writeValue(_buf, obj.decode_ms);
    }

    template<>
    inline gm_structs::FFmpegPlayerStats readValue<gm_structs::FFmpegPlayerStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegPlayerStats obj;
        obj.video_decoder = gm::wire::codec::readValue<std::string>(_buf);
        obj.audio_decoder = gm::wire::codec::readValue<std::string>(_buf);
        obj.hardware = gm::wire::codec::readValue<std::string>(_buf);
        obj.frames_decoded = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frames_shown = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frames_dropped = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frames_queued = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.audio_queued = gm::wire::codec::readValue<double>(_buf);
        obj.audio_underruns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sync_offset = gm::wire::codec::readValue<double>(_buf);
        obj.decode_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegRecorderOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegRecorderOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.frame_rate);
        gm::wire::codec::writeValue(_buf, obj.video_codec);
        gm::wire::codec::writeValue(_buf, obj.video_bitrate);
        gm::wire::codec::writeValue(_buf, obj.keyframe_interval);
        gm::wire::codec::writeValue(_buf, obj.hardware);
        gm::wire::codec::writeValue(_buf, obj.alpha);
        gm::wire::codec::writeValue(_buf, obj.audio_codec);
        gm::wire::codec::writeValue(_buf, obj.audio);
        gm::wire::codec::writeValue(_buf, obj.audio_capture);
        gm::wire::codec::writeValue(_buf, obj.audio_bitrate);
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.realtime);
        gm::wire::codec::writeValue(_buf, obj.queue_frames);
        gm::wire::codec::writeValue(_buf, obj.title);
        gm::wire::codec::writeValue(_buf, obj.gif_local_palettes);
    }

    template<>
    inline gm_structs::FFmpegRecorderOptions readValue<gm_structs::FFmpegRecorderOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegRecorderOptions obj;
        obj.frame_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.video_codec = gm::wire::codec::readOptional<gm_enums::FFmpegVideoCodec>(_buf);
        obj.video_bitrate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.keyframe_interval = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.hardware = gm::wire::codec::readOptional<gm_enums::FFmpegHardware>(_buf);
        obj.alpha = gm::wire::codec::readOptional<bool>(_buf);
        obj.audio_codec = gm::wire::codec::readOptional<gm_enums::FFmpegAudioCodec>(_buf);
        obj.audio = gm::wire::codec::readOptional<bool>(_buf);
        obj.audio_capture = gm::wire::codec::readOptional<gm_enums::FFmpegAudioCapture>(_buf);
        obj.audio_bitrate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.channels = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.realtime = gm::wire::codec::readOptional<bool>(_buf);
        obj.queue_frames = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.title = gm::wire::codec::readOptional<std::string>(_buf);
        obj.gif_local_palettes = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegRecorderEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegRecorderEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.recorder);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.video_encoder);
        gm::wire::codec::writeValue(_buf, obj.audio_encoder);
        gm::wire::codec::writeValue(_buf, obj.hardware);
        gm::wire::codec::writeValue(_buf, obj.frames);
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.bytes);
    }

    template<>
    inline gm_structs::FFmpegRecorderEvent readValue<gm_structs::FFmpegRecorderEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegRecorderEvent obj;
        obj.recorder = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.type = gm::wire::codec::readValue<gm_enums::FFmpegRecorderEventType>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.video_encoder = gm::wire::codec::readValue<std::string>(_buf);
        obj.audio_encoder = gm::wire::codec::readValue<std::string>(_buf);
        obj.hardware = gm::wire::codec::readValue<bool>(_buf);
        obj.frames = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.duration = gm::wire::codec::readValue<double>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegRecorderStats>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegRecorderStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.time);
        gm::wire::codec::writeValue(_buf, obj.frames);
        gm::wire::codec::writeValue(_buf, obj.frames_queued);
        gm::wire::codec::writeValue(_buf, obj.frames_dropped);
        gm::wire::codec::writeValue(_buf, obj.bytes);
        gm::wire::codec::writeValue(_buf, obj.encode_ms);
    }

    template<>
    inline gm_structs::FFmpegRecorderStats readValue<gm_structs::FFmpegRecorderStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegRecorderStats obj;
        obj.time = gm::wire::codec::readValue<double>(_buf);
        obj.frames = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frames_queued = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frames_dropped = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        obj.encode_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegThumbnailResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegThumbnailResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.image);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.time);
    }

    template<>
    inline gm_structs::FFmpegThumbnailResult readValue<gm_structs::FFmpegThumbnailResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegThumbnailResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.image = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.time = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegAudioClipResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegAudioClipResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.clip);
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.bytes);
        gm::wire::codec::writeValue(_buf, obj.duration);
    }

    template<>
    inline gm_structs::FFmpegAudioClipResult readValue<gm_structs::FFmpegAudioClipResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegAudioClipResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.clip = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sample_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.channels = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.duration = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegMediaInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegMediaInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.bit_rate);
        gm::wire::codec::writeValue(_buf, obj.seekable);
        gm::wire::codec::writeValue(_buf, obj.has_video);
        gm::wire::codec::writeValue(_buf, obj.has_audio);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.coded_width);
        gm::wire::codec::writeValue(_buf, obj.coded_height);
        gm::wire::codec::writeValue(_buf, obj.rotation);
        gm::wire::codec::writeValue(_buf, obj.frame_rate);
        gm::wire::codec::writeValue(_buf, obj.video_codec);
        gm::wire::codec::writeValue(_buf, obj.video_profile);
        gm::wire::codec::writeValue(_buf, obj.video_bit_rate);
        gm::wire::codec::writeValue(_buf, obj.pixel_format);
        gm::wire::codec::writeValue(_buf, obj.bit_depth);
        gm::wire::codec::writeValue(_buf, obj.has_alpha);
        gm::wire::codec::writeValue(_buf, obj.is_hdr);
        gm::wire::codec::writeValue(_buf, obj.audio_tracks);
        gm::wire::codec::writeValue(_buf, obj.tags);
        gm::wire::codec::writeValue(_buf, obj.chapters);
    }

    template<>
    inline gm_structs::FFmpegMediaInfo readValue<gm_structs::FFmpegMediaInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegMediaInfo obj;
        obj.format = gm::wire::codec::readValue<std::string>(_buf);
        obj.duration = gm::wire::codec::readValue<double>(_buf);
        obj.bit_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.seekable = gm::wire::codec::readValue<bool>(_buf);
        obj.has_video = gm::wire::codec::readValue<bool>(_buf);
        obj.has_audio = gm::wire::codec::readValue<bool>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.coded_width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.coded_height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rotation = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.frame_rate = gm::wire::codec::readValue<double>(_buf);
        obj.video_codec = gm::wire::codec::readValue<std::string>(_buf);
        obj.video_profile = gm::wire::codec::readValue<std::string>(_buf);
        obj.video_bit_rate = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.pixel_format = gm::wire::codec::readValue<std::string>(_buf);
        obj.bit_depth = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.has_alpha = gm::wire::codec::readValue<bool>(_buf);
        obj.is_hdr = gm::wire::codec::readValue<bool>(_buf);
        obj.audio_tracks = gm::wire::codec::readVector<gm_structs::FFmpegAudioTrack>(_buf);
        obj.tags = gm::wire::codec::readVector<gm_structs::FFmpegTag>(_buf);
        obj.chapters = gm::wire::codec::readVector<gm_structs::FFmpegChapter>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegPlayerEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegPlayerEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.player);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.position);
        gm::wire::codec::writeValue(_buf, obj.info);
    }

    template<>
    inline gm_structs::FFmpegPlayerEvent readValue<gm_structs::FFmpegPlayerEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegPlayerEvent obj;
        obj.player = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.type = gm::wire::codec::readValue<gm_enums::FFmpegPlayerEventType>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.position = gm::wire::codec::readValue<double>(_buf);
        obj.info = gm::wire::codec::readOptional<gm_structs::FFmpegMediaInfo>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::FFmpegProbeResult>(gm::byteio::IByteWriter& _buf, const gm_structs::FFmpegProbeResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.info);
    }

    template<>
    inline gm_structs::FFmpegProbeResult readValue<gm_structs::FFmpegProbeResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::FFmpegProbeResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.info = gm::wire::codec::readOptional<gm_structs::FFmpegMediaInfo>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::FFmpegTag>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegChapter>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegAudioTrack>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegPlayerOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegFrameInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegPlayerStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegRecorderOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegRecorderEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegRecorderStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegThumbnailResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegAudioClipResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegMediaInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 11;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegPlayerEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 12;
    };

    template<>
    struct gm_struct_traits<gm_structs::FFmpegProbeResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 13;
    };

}

bool ffmpeg_is_supported();
std::string ffmpeg_get_version();
std::string ffmpeg_get_license();
std::string ffmpeg_get_configuration();
std::string ffmpeg_last_error();
std::int32_t ffmpeg_set_log_level(std::int32_t level);
std::int32_t ffmpeg_set_folders(std::string_view save_folder, std::string_view included_folder);
void ffmpeg_shutdown();
std::int32_t ffmpeg_get_open_count();
std::string ffmpeg_find_video_encoder(std::int32_t codec, std::int32_t hardware);
std::string ffmpeg_memory_file_create(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size, std::string_view name);
std::int32_t ffmpeg_memory_file_free(std::string_view path);
std::int32_t ffmpeg_player_open(std::string_view path, const std::optional<gm_structs::FFmpegPlayerOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t ffmpeg_player_close(std::int32_t player);
std::int32_t ffmpeg_player_play(std::int32_t player);
std::int32_t ffmpeg_player_pause(std::int32_t player);
std::int32_t ffmpeg_player_get_state(std::int32_t player);
std::int32_t ffmpeg_player_seek(std::int32_t player, double seconds, bool accurate);
std::int32_t ffmpeg_player_step(std::int32_t player);
double ffmpeg_player_get_position(std::int32_t player);
double ffmpeg_player_get_duration(std::int32_t player);
std::int32_t ffmpeg_player_set_playback_rate(std::int32_t player, double rate);
double ffmpeg_player_get_playback_rate(std::int32_t player);
std::int32_t ffmpeg_player_set_loop(std::int32_t player, bool loop);
bool ffmpeg_player_get_loop(std::int32_t player);
std::int32_t ffmpeg_player_set_volume(std::int32_t player, double volume);
double ffmpeg_player_get_volume(std::int32_t player);
std::optional<gm_structs::FFmpegMediaInfo> ffmpeg_player_get_info(std::int32_t player);
std::optional<gm_structs::FFmpegPlayerStats> ffmpeg_player_get_stats(std::int32_t player);
std::int32_t ffmpeg_player_update(std::int32_t player);
std::optional<gm_structs::FFmpegFrameInfo> ffmpeg_player_get_frame_info(std::int32_t player);
std::int32_t ffmpeg_player_read_frame(std::int32_t player, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ffmpeg_player_read_frame_rgba(std::int32_t player, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height);
std::int32_t ffmpeg_probe(std::string_view path, const gm::wire::GMFunction& callback);
std::int32_t ffmpeg_thumbnail(std::string_view path, double seconds, std::int32_t max_width, std::int32_t max_height, const gm::wire::GMFunction& callback);
std::int32_t ffmpeg_image_read(std::int32_t image, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ffmpeg_image_free(std::int32_t image);
std::int32_t ffmpeg_audio_clip_load(std::string_view path, std::int32_t sample_rate, std::int32_t channels, const gm::wire::GMFunction& callback);
std::int32_t ffmpeg_audio_clip_read(std::int32_t clip, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t ffmpeg_audio_clip_free(std::int32_t clip);
std::int32_t ffmpeg_recorder_start(std::string_view path, std::int32_t width, std::int32_t height, const std::optional<gm_structs::FFmpegRecorderOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t ffmpeg_recorder_finish(std::int32_t recorder);
std::int32_t ffmpeg_recorder_cancel(std::int32_t recorder);
bool ffmpeg_recorder_is_open(std::int32_t recorder);
std::int32_t ffmpeg_recorder_set_paused(std::int32_t recorder, bool paused);
bool ffmpeg_recorder_is_frame_due(std::int32_t recorder);
std::int32_t ffmpeg_recorder_get_pixel_format(std::int32_t recorder);
std::int32_t ffmpeg_recorder_get_width(std::int32_t recorder);
std::int32_t ffmpeg_recorder_get_height(std::int32_t recorder);
std::int32_t ffmpeg_recorder_add_frame(std::int32_t recorder, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t pixel_format);
std::int32_t ffmpeg_recorder_add_audio(std::int32_t recorder, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t bytes, std::int32_t sample_format, std::int32_t sample_rate, std::int32_t channels);
std::int32_t ffmpeg_recorder_mix_audio(std::int32_t recorder, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t bytes, std::int32_t sample_format, std::int32_t sample_rate, std::int32_t channels, double gain, double delay);
std::optional<gm_structs::FFmpegRecorderStats> ffmpeg_recorder_get_stats(std::int32_t recorder);
