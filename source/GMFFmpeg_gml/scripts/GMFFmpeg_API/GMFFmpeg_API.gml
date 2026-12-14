// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum FFmpegError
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
}

enum FFmpegPlayerState
{
    Closed = 0,
    Opening = 1,
    Paused = 2,
    Playing = 3,
    Buffering = 4,
    Ended = 5,
    Failed = 6
}

enum FFmpegPlayerEventType
{
    Opened = 0,
    Ended = 1,
    Looped = 2,
    Seeked = 3,
    BufferingStart = 4,
    BufferingEnd = 5,
    Error = 6
}

enum FFmpegRecorderEventType
{
    Started = 0,
    Finished = 1,
    Cancelled = 2,
    Error = 3
}

enum FFmpegHardware
{
    Auto = 0,
    Off = 1,
    Only = 2
}

enum FFmpegVideoCodec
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
}

enum FFmpegAudioCodec
{
    Auto = 0,
    None = 1,
    AAC = 2,
    Opus = 3,
    FLAC = 4,
    PCM = 5
}

enum FFmpegAudioCapture
{
    None = 0,
    Game = 1,
    Microphone = 2
}

enum FFmpegPixelFormat
{
    Rgba = 0,
    PackedI420 = 1,
    PackedNv12 = 2,
    PackedI420Alpha = 3
}

enum FFmpegSampleFormat
{
    S16 = 0,
    F32 = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.FFmpegTag}
 */
function FFmpegTag() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 717519336;

    self.key = undefined;
    self.text = undefined;

}

/**
 * @returns {Struct.FFmpegChapter}
 */
function FFmpegChapter() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1783067245;

    self.title = undefined;
    self.start_time = undefined;
    self.end_time = undefined;

}

/**
 * @returns {Struct.FFmpegAudioTrack}
 */
function FFmpegAudioTrack() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3840258257;

    self.codec = undefined;
    self.sample_rate = undefined;
    self.channels = undefined;
    self.bit_rate = undefined;
    self.language = undefined;
    self.title = undefined;

}

/**
 * @returns {Struct.FFmpegPlayerOptions}
 */
function FFmpegPlayerOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3066782653;

    self.autoplay = undefined;
    self.loop = undefined;
    self.volume = undefined;
    self.playback_rate = undefined;
    self.start_time = undefined;
    self.hardware = undefined;
    self.video = undefined;
    self.audio = undefined;
    self.audio_track = undefined;
    self.buffer_frames = undefined;
    self.network_timeout = undefined;
    self.http_headers = undefined;

}

/**
 * @returns {Struct.FFmpegFrameInfo}
 */
function FFmpegFrameInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1278131877;

    self.pixel_format = undefined;
    self.width = undefined;
    self.height = undefined;
    self.packed_width = undefined;
    self.packed_height = undefined;
    self.bytes = undefined;
    self.rotation = undefined;
    self.time = undefined;
    self.serial = undefined;
    self.y_offset = undefined;
    self.y_scale = undefined;
    self.r_v = undefined;
    self.g_u = undefined;
    self.g_v = undefined;
    self.b_u = undefined;

}

/**
 * @returns {Struct.FFmpegPlayerStats}
 */
function FFmpegPlayerStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 565323844;

    self.video_decoder = undefined;
    self.audio_decoder = undefined;
    self.hardware = undefined;
    self.frames_decoded = undefined;
    self.frames_shown = undefined;
    self.frames_dropped = undefined;
    self.frames_queued = undefined;
    self.audio_queued = undefined;
    self.audio_underruns = undefined;
    self.sync_offset = undefined;
    self.decode_ms = undefined;

}

/**
 * @returns {Struct.FFmpegRecorderOptions}
 */
function FFmpegRecorderOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2982711120;

    self.frame_rate = undefined;
    self.video_codec = undefined;
    self.video_bitrate = undefined;
    self.keyframe_interval = undefined;
    self.hardware = undefined;
    self.alpha = undefined;
    self.audio_codec = undefined;
    self.audio = undefined;
    self.audio_capture = undefined;
    self.audio_bitrate = undefined;
    self.sample_rate = undefined;
    self.channels = undefined;
    self.realtime = undefined;
    self.queue_frames = undefined;
    self.title = undefined;
    self.gif_local_palettes = undefined;

}

/**
 * @returns {Struct.FFmpegRecorderEvent}
 */
function FFmpegRecorderEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2183597066;

    self.recorder = undefined;
    self.type = undefined;
    self.error = undefined;
    self.message = undefined;
    self.path = undefined;
    self.video_encoder = undefined;
    self.audio_encoder = undefined;
    self.hardware = undefined;
    self.frames = undefined;
    self.duration = undefined;
    self.bytes = undefined;

}

/**
 * @returns {Struct.FFmpegRecorderStats}
 */
function FFmpegRecorderStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1629842533;

    self.time = undefined;
    self.frames = undefined;
    self.frames_queued = undefined;
    self.frames_dropped = undefined;
    self.bytes = undefined;
    self.encode_ms = undefined;

}

/**
 * @returns {Struct.FFmpegThumbnailResult}
 */
function FFmpegThumbnailResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1423427853;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.path = undefined;
    self.image = undefined;
    self.width = undefined;
    self.height = undefined;
    self.time = undefined;

}

/**
 * @returns {Struct.FFmpegAudioClipResult}
 */
function FFmpegAudioClipResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1442996429;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.path = undefined;
    self.clip = undefined;
    self.sample_rate = undefined;
    self.channels = undefined;
    self.bytes = undefined;
    self.duration = undefined;

}

/**
 * @returns {Struct.FFmpegMediaInfo}
 */
function FFmpegMediaInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1756064144;

    self.format = undefined;
    self.duration = undefined;
    self.bit_rate = undefined;
    self.seekable = undefined;
    self.has_video = undefined;
    self.has_audio = undefined;
    self.width = undefined;
    self.height = undefined;
    self.coded_width = undefined;
    self.coded_height = undefined;
    self.rotation = undefined;
    self.frame_rate = undefined;
    self.video_codec = undefined;
    self.video_profile = undefined;
    self.video_bit_rate = undefined;
    self.pixel_format = undefined;
    self.bit_depth = undefined;
    self.has_alpha = undefined;
    self.is_hdr = undefined;
    self.audio_tracks = undefined;
    self.tags = undefined;
    self.chapters = undefined;

}

/**
 * @returns {Struct.FFmpegPlayerEvent}
 */
function FFmpegPlayerEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4264582983;

    self.player = undefined;
    self.type = undefined;
    self.error = undefined;
    self.message = undefined;
    self.position = undefined;
    self.info = undefined;

}

/**
 * @returns {Struct.FFmpegProbeResult}
 */
function FFmpegProbeResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 475797595;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.path = undefined;
    self.info = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __FFmpegTag_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegTag} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegTag_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: key, type: String
        if (!is_string(self.key)) show_error($"{_where} :: self.key expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.key));
        buffer_write(_buffer, buffer_string, self.key);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

    }
}

/**
 * @func __FFmpegTag_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegTag}
 * @ignore
 */
function __FFmpegTag_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegTag();
    with (_inst)
    {
        // field: key, type: String
        buffer_read(_buffer, buffer_u32);
        self.key = buffer_read(_buffer, buffer_string);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FFmpegChapter_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegChapter} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegChapter_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: title, type: String
        if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
        buffer_write(_buffer, buffer_string, self.title);

        // field: start_time, type: Float64
        if (!is_numeric(self.start_time)) show_error($"{_where} :: self.start_time expected number", true);
        buffer_write(_buffer, buffer_f64, self.start_time);

        // field: end_time, type: Float64
        if (!is_numeric(self.end_time)) show_error($"{_where} :: self.end_time expected number", true);
        buffer_write(_buffer, buffer_f64, self.end_time);

    }
}

/**
 * @func __FFmpegChapter_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegChapter}
 * @ignore
 */
function __FFmpegChapter_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegChapter();
    with (_inst)
    {
        // field: title, type: String
        buffer_read(_buffer, buffer_u32);
        self.title = buffer_read(_buffer, buffer_string);

        // field: start_time, type: Float64
        self.start_time = buffer_read(_buffer, buffer_f64);

        // field: end_time, type: Float64
        self.end_time = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegAudioTrack_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegAudioTrack} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegAudioTrack_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: codec, type: String
        if (!is_string(self.codec)) show_error($"{_where} :: self.codec expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.codec));
        buffer_write(_buffer, buffer_string, self.codec);

        // field: sample_rate, type: Int32
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.sample_rate);

        // field: channels, type: Int32
        if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
        buffer_write(_buffer, buffer_s32, self.channels);

        // field: bit_rate, type: Int32
        if (!is_numeric(self.bit_rate)) show_error($"{_where} :: self.bit_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.bit_rate);

        // field: language, type: String
        if (!is_string(self.language)) show_error($"{_where} :: self.language expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.language));
        buffer_write(_buffer, buffer_string, self.language);

        // field: title, type: String
        if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
        buffer_write(_buffer, buffer_string, self.title);

    }
}

/**
 * @func __FFmpegAudioTrack_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegAudioTrack}
 * @ignore
 */
function __FFmpegAudioTrack_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegAudioTrack();
    with (_inst)
    {
        // field: codec, type: String
        buffer_read(_buffer, buffer_u32);
        self.codec = buffer_read(_buffer, buffer_string);

        // field: sample_rate, type: Int32
        self.sample_rate = buffer_read(_buffer, buffer_s32);

        // field: channels, type: Int32
        self.channels = buffer_read(_buffer, buffer_s32);

        // field: bit_rate, type: Int32
        self.bit_rate = buffer_read(_buffer, buffer_s32);

        // field: language, type: String
        buffer_read(_buffer, buffer_u32);
        self.language = buffer_read(_buffer, buffer_string);

        // field: title, type: String
        buffer_read(_buffer, buffer_u32);
        self.title = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __FFmpegPlayerOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegPlayerOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegPlayerOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: autoplay, type: optional<Bool>
        if (is_undefined(self.autoplay))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.autoplay)) show_error($"{_where} :: self.autoplay expected bool", true);
            buffer_write(_buffer, buffer_bool, self.autoplay);
        }

        // field: loop, type: optional<Bool>
        if (is_undefined(self.loop))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.loop)) show_error($"{_where} :: self.loop expected bool", true);
            buffer_write(_buffer, buffer_bool, self.loop);
        }

        // field: volume, type: optional<Float64>
        if (is_undefined(self.volume))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.volume)) show_error($"{_where} :: self.volume expected number", true);
            buffer_write(_buffer, buffer_f64, self.volume);
        }

        // field: playback_rate, type: optional<Float64>
        if (is_undefined(self.playback_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.playback_rate)) show_error($"{_where} :: self.playback_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.playback_rate);
        }

        // field: start_time, type: optional<Float64>
        if (is_undefined(self.start_time))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.start_time)) show_error($"{_where} :: self.start_time expected number", true);
            buffer_write(_buffer, buffer_f64, self.start_time);
        }

        // field: hardware, type: optional<enum FFmpegHardware>
        if (is_undefined(self.hardware))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.hardware)) show_error($"{_where} :: self.hardware expected number", true);
            buffer_write(_buffer, buffer_s32, self.hardware);
        }

        // field: video, type: optional<Bool>
        if (is_undefined(self.video))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.video)) show_error($"{_where} :: self.video expected bool", true);
            buffer_write(_buffer, buffer_bool, self.video);
        }

        // field: audio, type: optional<Bool>
        if (is_undefined(self.audio))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.audio)) show_error($"{_where} :: self.audio expected bool", true);
            buffer_write(_buffer, buffer_bool, self.audio);
        }

        // field: audio_track, type: optional<Int32>
        if (is_undefined(self.audio_track))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.audio_track)) show_error($"{_where} :: self.audio_track expected number", true);
            buffer_write(_buffer, buffer_s32, self.audio_track);
        }

        // field: buffer_frames, type: optional<Int32>
        if (is_undefined(self.buffer_frames))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.buffer_frames)) show_error($"{_where} :: self.buffer_frames expected number", true);
            buffer_write(_buffer, buffer_s32, self.buffer_frames);
        }

        // field: network_timeout, type: optional<Float64>
        if (is_undefined(self.network_timeout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.network_timeout)) show_error($"{_where} :: self.network_timeout expected number", true);
            buffer_write(_buffer, buffer_f64, self.network_timeout);
        }

        // field: http_headers, type: optional<String>
        if (is_undefined(self.http_headers))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.http_headers)) show_error($"{_where} :: self.http_headers expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.http_headers));
            buffer_write(_buffer, buffer_string, self.http_headers);
        }

    }
}

/**
 * @func __FFmpegPlayerOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegPlayerOptions}
 * @ignore
 */
function __FFmpegPlayerOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegPlayerOptions();
    with (_inst)
    {
        // field: autoplay, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.autoplay = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.autoplay = undefined;
        }

        // field: loop, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.loop = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.loop = undefined;
        }

        // field: volume, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.volume = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.volume = undefined;
        }

        // field: playback_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.playback_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.playback_rate = undefined;
        }

        // field: start_time, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.start_time = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.start_time = undefined;
        }

        // field: hardware, type: optional<enum FFmpegHardware>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.hardware = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.hardware = undefined;
        }

        // field: video, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.video = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.video = undefined;
        }

        // field: audio, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.audio = undefined;
        }

        // field: audio_track, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio_track = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.audio_track = undefined;
        }

        // field: buffer_frames, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.buffer_frames = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.buffer_frames = undefined;
        }

        // field: network_timeout, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.network_timeout = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.network_timeout = undefined;
        }

        // field: http_headers, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.http_headers = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.http_headers = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FFmpegFrameInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegFrameInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegFrameInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: pixel_format, type: enum FFmpegPixelFormat

        if (!is_numeric(self.pixel_format)) show_error($"{_where} :: self.pixel_format expected number", true);
        buffer_write(_buffer, buffer_s32, self.pixel_format);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: packed_width, type: Int32
        if (!is_numeric(self.packed_width)) show_error($"{_where} :: self.packed_width expected number", true);
        buffer_write(_buffer, buffer_s32, self.packed_width);

        // field: packed_height, type: Int32
        if (!is_numeric(self.packed_height)) show_error($"{_where} :: self.packed_height expected number", true);
        buffer_write(_buffer, buffer_s32, self.packed_height);

        // field: bytes, type: Int32
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_s32, self.bytes);

        // field: rotation, type: Int32
        if (!is_numeric(self.rotation)) show_error($"{_where} :: self.rotation expected number", true);
        buffer_write(_buffer, buffer_s32, self.rotation);

        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: serial, type: Int32
        if (!is_numeric(self.serial)) show_error($"{_where} :: self.serial expected number", true);
        buffer_write(_buffer, buffer_s32, self.serial);

        // field: y_offset, type: Float64
        if (!is_numeric(self.y_offset)) show_error($"{_where} :: self.y_offset expected number", true);
        buffer_write(_buffer, buffer_f64, self.y_offset);

        // field: y_scale, type: Float64
        if (!is_numeric(self.y_scale)) show_error($"{_where} :: self.y_scale expected number", true);
        buffer_write(_buffer, buffer_f64, self.y_scale);

        // field: r_v, type: Float64
        if (!is_numeric(self.r_v)) show_error($"{_where} :: self.r_v expected number", true);
        buffer_write(_buffer, buffer_f64, self.r_v);

        // field: g_u, type: Float64
        if (!is_numeric(self.g_u)) show_error($"{_where} :: self.g_u expected number", true);
        buffer_write(_buffer, buffer_f64, self.g_u);

        // field: g_v, type: Float64
        if (!is_numeric(self.g_v)) show_error($"{_where} :: self.g_v expected number", true);
        buffer_write(_buffer, buffer_f64, self.g_v);

        // field: b_u, type: Float64
        if (!is_numeric(self.b_u)) show_error($"{_where} :: self.b_u expected number", true);
        buffer_write(_buffer, buffer_f64, self.b_u);

    }
}

/**
 * @func __FFmpegFrameInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegFrameInfo}
 * @ignore
 */
function __FFmpegFrameInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegFrameInfo();
    with (_inst)
    {
        // field: pixel_format, type: enum FFmpegPixelFormat
        self.pixel_format = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: packed_width, type: Int32
        self.packed_width = buffer_read(_buffer, buffer_s32);

        // field: packed_height, type: Int32
        self.packed_height = buffer_read(_buffer, buffer_s32);

        // field: bytes, type: Int32
        self.bytes = buffer_read(_buffer, buffer_s32);

        // field: rotation, type: Int32
        self.rotation = buffer_read(_buffer, buffer_s32);

        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: serial, type: Int32
        self.serial = buffer_read(_buffer, buffer_s32);

        // field: y_offset, type: Float64
        self.y_offset = buffer_read(_buffer, buffer_f64);

        // field: y_scale, type: Float64
        self.y_scale = buffer_read(_buffer, buffer_f64);

        // field: r_v, type: Float64
        self.r_v = buffer_read(_buffer, buffer_f64);

        // field: g_u, type: Float64
        self.g_u = buffer_read(_buffer, buffer_f64);

        // field: g_v, type: Float64
        self.g_v = buffer_read(_buffer, buffer_f64);

        // field: b_u, type: Float64
        self.b_u = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegPlayerStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegPlayerStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegPlayerStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: video_decoder, type: String
        if (!is_string(self.video_decoder)) show_error($"{_where} :: self.video_decoder expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.video_decoder));
        buffer_write(_buffer, buffer_string, self.video_decoder);

        // field: audio_decoder, type: String
        if (!is_string(self.audio_decoder)) show_error($"{_where} :: self.audio_decoder expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.audio_decoder));
        buffer_write(_buffer, buffer_string, self.audio_decoder);

        // field: hardware, type: String
        if (!is_string(self.hardware)) show_error($"{_where} :: self.hardware expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.hardware));
        buffer_write(_buffer, buffer_string, self.hardware);

        // field: frames_decoded, type: Int32
        if (!is_numeric(self.frames_decoded)) show_error($"{_where} :: self.frames_decoded expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_decoded);

        // field: frames_shown, type: Int32
        if (!is_numeric(self.frames_shown)) show_error($"{_where} :: self.frames_shown expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_shown);

        // field: frames_dropped, type: Int32
        if (!is_numeric(self.frames_dropped)) show_error($"{_where} :: self.frames_dropped expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_dropped);

        // field: frames_queued, type: Int32
        if (!is_numeric(self.frames_queued)) show_error($"{_where} :: self.frames_queued expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_queued);

        // field: audio_queued, type: Float64
        if (!is_numeric(self.audio_queued)) show_error($"{_where} :: self.audio_queued expected number", true);
        buffer_write(_buffer, buffer_f64, self.audio_queued);

        // field: audio_underruns, type: Int32
        if (!is_numeric(self.audio_underruns)) show_error($"{_where} :: self.audio_underruns expected number", true);
        buffer_write(_buffer, buffer_s32, self.audio_underruns);

        // field: sync_offset, type: Float64
        if (!is_numeric(self.sync_offset)) show_error($"{_where} :: self.sync_offset expected number", true);
        buffer_write(_buffer, buffer_f64, self.sync_offset);

        // field: decode_ms, type: Float64
        if (!is_numeric(self.decode_ms)) show_error($"{_where} :: self.decode_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.decode_ms);

    }
}

/**
 * @func __FFmpegPlayerStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegPlayerStats}
 * @ignore
 */
function __FFmpegPlayerStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegPlayerStats();
    with (_inst)
    {
        // field: video_decoder, type: String
        buffer_read(_buffer, buffer_u32);
        self.video_decoder = buffer_read(_buffer, buffer_string);

        // field: audio_decoder, type: String
        buffer_read(_buffer, buffer_u32);
        self.audio_decoder = buffer_read(_buffer, buffer_string);

        // field: hardware, type: String
        buffer_read(_buffer, buffer_u32);
        self.hardware = buffer_read(_buffer, buffer_string);

        // field: frames_decoded, type: Int32
        self.frames_decoded = buffer_read(_buffer, buffer_s32);

        // field: frames_shown, type: Int32
        self.frames_shown = buffer_read(_buffer, buffer_s32);

        // field: frames_dropped, type: Int32
        self.frames_dropped = buffer_read(_buffer, buffer_s32);

        // field: frames_queued, type: Int32
        self.frames_queued = buffer_read(_buffer, buffer_s32);

        // field: audio_queued, type: Float64
        self.audio_queued = buffer_read(_buffer, buffer_f64);

        // field: audio_underruns, type: Int32
        self.audio_underruns = buffer_read(_buffer, buffer_s32);

        // field: sync_offset, type: Float64
        self.sync_offset = buffer_read(_buffer, buffer_f64);

        // field: decode_ms, type: Float64
        self.decode_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegRecorderOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegRecorderOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegRecorderOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: frame_rate, type: optional<Float64>
        if (is_undefined(self.frame_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.frame_rate)) show_error($"{_where} :: self.frame_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.frame_rate);
        }

        // field: video_codec, type: optional<enum FFmpegVideoCodec>
        if (is_undefined(self.video_codec))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.video_codec)) show_error($"{_where} :: self.video_codec expected number", true);
            buffer_write(_buffer, buffer_s32, self.video_codec);
        }

        // field: video_bitrate, type: optional<Int32>
        if (is_undefined(self.video_bitrate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.video_bitrate)) show_error($"{_where} :: self.video_bitrate expected number", true);
            buffer_write(_buffer, buffer_s32, self.video_bitrate);
        }

        // field: keyframe_interval, type: optional<Int32>
        if (is_undefined(self.keyframe_interval))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.keyframe_interval)) show_error($"{_where} :: self.keyframe_interval expected number", true);
            buffer_write(_buffer, buffer_s32, self.keyframe_interval);
        }

        // field: hardware, type: optional<enum FFmpegHardware>
        if (is_undefined(self.hardware))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.hardware)) show_error($"{_where} :: self.hardware expected number", true);
            buffer_write(_buffer, buffer_s32, self.hardware);
        }

        // field: alpha, type: optional<Bool>
        if (is_undefined(self.alpha))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.alpha)) show_error($"{_where} :: self.alpha expected bool", true);
            buffer_write(_buffer, buffer_bool, self.alpha);
        }

        // field: audio_codec, type: optional<enum FFmpegAudioCodec>
        if (is_undefined(self.audio_codec))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.audio_codec)) show_error($"{_where} :: self.audio_codec expected number", true);
            buffer_write(_buffer, buffer_s32, self.audio_codec);
        }

        // field: audio, type: optional<Bool>
        if (is_undefined(self.audio))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.audio)) show_error($"{_where} :: self.audio expected bool", true);
            buffer_write(_buffer, buffer_bool, self.audio);
        }

        // field: audio_capture, type: optional<enum FFmpegAudioCapture>
        if (is_undefined(self.audio_capture))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.audio_capture)) show_error($"{_where} :: self.audio_capture expected number", true);
            buffer_write(_buffer, buffer_s32, self.audio_capture);
        }

        // field: audio_bitrate, type: optional<Int32>
        if (is_undefined(self.audio_bitrate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.audio_bitrate)) show_error($"{_where} :: self.audio_bitrate expected number", true);
            buffer_write(_buffer, buffer_s32, self.audio_bitrate);
        }

        // field: sample_rate, type: optional<Int32>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.sample_rate);
        }

        // field: channels, type: optional<Int32>
        if (is_undefined(self.channels))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
            buffer_write(_buffer, buffer_s32, self.channels);
        }

        // field: realtime, type: optional<Bool>
        if (is_undefined(self.realtime))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.realtime)) show_error($"{_where} :: self.realtime expected bool", true);
            buffer_write(_buffer, buffer_bool, self.realtime);
        }

        // field: queue_frames, type: optional<Int32>
        if (is_undefined(self.queue_frames))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.queue_frames)) show_error($"{_where} :: self.queue_frames expected number", true);
            buffer_write(_buffer, buffer_s32, self.queue_frames);
        }

        // field: title, type: optional<String>
        if (is_undefined(self.title))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
            buffer_write(_buffer, buffer_string, self.title);
        }

        // field: gif_local_palettes, type: optional<Bool>
        if (is_undefined(self.gif_local_palettes))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.gif_local_palettes)) show_error($"{_where} :: self.gif_local_palettes expected bool", true);
            buffer_write(_buffer, buffer_bool, self.gif_local_palettes);
        }

    }
}

/**
 * @func __FFmpegRecorderOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegRecorderOptions}
 * @ignore
 */
function __FFmpegRecorderOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegRecorderOptions();
    with (_inst)
    {
        // field: frame_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.frame_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.frame_rate = undefined;
        }

        // field: video_codec, type: optional<enum FFmpegVideoCodec>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.video_codec = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.video_codec = undefined;
        }

        // field: video_bitrate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.video_bitrate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.video_bitrate = undefined;
        }

        // field: keyframe_interval, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.keyframe_interval = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.keyframe_interval = undefined;
        }

        // field: hardware, type: optional<enum FFmpegHardware>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.hardware = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.hardware = undefined;
        }

        // field: alpha, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.alpha = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.alpha = undefined;
        }

        // field: audio_codec, type: optional<enum FFmpegAudioCodec>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio_codec = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.audio_codec = undefined;
        }

        // field: audio, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.audio = undefined;
        }

        // field: audio_capture, type: optional<enum FFmpegAudioCapture>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio_capture = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.audio_capture = undefined;
        }

        // field: audio_bitrate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.audio_bitrate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.audio_bitrate = undefined;
        }

        // field: sample_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: channels, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.channels = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.channels = undefined;
        }

        // field: realtime, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.realtime = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.realtime = undefined;
        }

        // field: queue_frames, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.queue_frames = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.queue_frames = undefined;
        }

        // field: title, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.title = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.title = undefined;
        }

        // field: gif_local_palettes, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gif_local_palettes = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.gif_local_palettes = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FFmpegRecorderEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegRecorderEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegRecorderEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: recorder, type: Int32
        if (!is_numeric(self.recorder)) show_error($"{_where} :: self.recorder expected number", true);
        buffer_write(_buffer, buffer_s32, self.recorder);

        // field: type, type: enum FFmpegRecorderEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: video_encoder, type: String
        if (!is_string(self.video_encoder)) show_error($"{_where} :: self.video_encoder expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.video_encoder));
        buffer_write(_buffer, buffer_string, self.video_encoder);

        // field: audio_encoder, type: String
        if (!is_string(self.audio_encoder)) show_error($"{_where} :: self.audio_encoder expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.audio_encoder));
        buffer_write(_buffer, buffer_string, self.audio_encoder);

        // field: hardware, type: Bool
        if (!is_bool(self.hardware)) show_error($"{_where} :: self.hardware expected bool", true);
        buffer_write(_buffer, buffer_bool, self.hardware);

        // field: frames, type: Int32
        if (!is_numeric(self.frames)) show_error($"{_where} :: self.frames expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames);

        // field: duration, type: Float64
        if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

    }
}

/**
 * @func __FFmpegRecorderEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegRecorderEvent}
 * @ignore
 */
function __FFmpegRecorderEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegRecorderEvent();
    with (_inst)
    {
        // field: recorder, type: Int32
        self.recorder = buffer_read(_buffer, buffer_s32);

        // field: type, type: enum FFmpegRecorderEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: video_encoder, type: String
        buffer_read(_buffer, buffer_u32);
        self.video_encoder = buffer_read(_buffer, buffer_string);

        // field: audio_encoder, type: String
        buffer_read(_buffer, buffer_u32);
        self.audio_encoder = buffer_read(_buffer, buffer_string);

        // field: hardware, type: Bool
        self.hardware = bool(buffer_read(_buffer, buffer_bool));

        // field: frames, type: Int32
        self.frames = buffer_read(_buffer, buffer_s32);

        // field: duration, type: Float64
        self.duration = buffer_read(_buffer, buffer_f64);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegRecorderStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegRecorderStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegRecorderStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

        // field: frames, type: Int32
        if (!is_numeric(self.frames)) show_error($"{_where} :: self.frames expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames);

        // field: frames_queued, type: Int32
        if (!is_numeric(self.frames_queued)) show_error($"{_where} :: self.frames_queued expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_queued);

        // field: frames_dropped, type: Int32
        if (!is_numeric(self.frames_dropped)) show_error($"{_where} :: self.frames_dropped expected number", true);
        buffer_write(_buffer, buffer_s32, self.frames_dropped);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

        // field: encode_ms, type: Float64
        if (!is_numeric(self.encode_ms)) show_error($"{_where} :: self.encode_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.encode_ms);

    }
}

/**
 * @func __FFmpegRecorderStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegRecorderStats}
 * @ignore
 */
function __FFmpegRecorderStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegRecorderStats();
    with (_inst)
    {
        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

        // field: frames, type: Int32
        self.frames = buffer_read(_buffer, buffer_s32);

        // field: frames_queued, type: Int32
        self.frames_queued = buffer_read(_buffer, buffer_s32);

        // field: frames_dropped, type: Int32
        self.frames_dropped = buffer_read(_buffer, buffer_s32);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

        // field: encode_ms, type: Float64
        self.encode_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegThumbnailResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegThumbnailResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegThumbnailResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: image, type: Int32
        if (!is_numeric(self.image)) show_error($"{_where} :: self.image expected number", true);
        buffer_write(_buffer, buffer_s32, self.image);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: time, type: Float64
        if (!is_numeric(self.time)) show_error($"{_where} :: self.time expected number", true);
        buffer_write(_buffer, buffer_f64, self.time);

    }
}

/**
 * @func __FFmpegThumbnailResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegThumbnailResult}
 * @ignore
 */
function __FFmpegThumbnailResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegThumbnailResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: image, type: Int32
        self.image = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: time, type: Float64
        self.time = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegAudioClipResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegAudioClipResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegAudioClipResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: clip, type: Int32
        if (!is_numeric(self.clip)) show_error($"{_where} :: self.clip expected number", true);
        buffer_write(_buffer, buffer_s32, self.clip);

        // field: sample_rate, type: Int32
        if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.sample_rate);

        // field: channels, type: Int32
        if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
        buffer_write(_buffer, buffer_s32, self.channels);

        // field: bytes, type: Int32
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_s32, self.bytes);

        // field: duration, type: Float64
        if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration);

    }
}

/**
 * @func __FFmpegAudioClipResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegAudioClipResult}
 * @ignore
 */
function __FFmpegAudioClipResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegAudioClipResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: clip, type: Int32
        self.clip = buffer_read(_buffer, buffer_s32);

        // field: sample_rate, type: Int32
        self.sample_rate = buffer_read(_buffer, buffer_s32);

        // field: channels, type: Int32
        self.channels = buffer_read(_buffer, buffer_s32);

        // field: bytes, type: Int32
        self.bytes = buffer_read(_buffer, buffer_s32);

        // field: duration, type: Float64
        self.duration = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __FFmpegMediaInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegMediaInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegMediaInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: format, type: String
        if (!is_string(self.format)) show_error($"{_where} :: self.format expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.format));
        buffer_write(_buffer, buffer_string, self.format);

        // field: duration, type: Float64
        if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration);

        // field: bit_rate, type: Int32
        if (!is_numeric(self.bit_rate)) show_error($"{_where} :: self.bit_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.bit_rate);

        // field: seekable, type: Bool
        if (!is_bool(self.seekable)) show_error($"{_where} :: self.seekable expected bool", true);
        buffer_write(_buffer, buffer_bool, self.seekable);

        // field: has_video, type: Bool
        if (!is_bool(self.has_video)) show_error($"{_where} :: self.has_video expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_video);

        // field: has_audio, type: Bool
        if (!is_bool(self.has_audio)) show_error($"{_where} :: self.has_audio expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_audio);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: coded_width, type: Int32
        if (!is_numeric(self.coded_width)) show_error($"{_where} :: self.coded_width expected number", true);
        buffer_write(_buffer, buffer_s32, self.coded_width);

        // field: coded_height, type: Int32
        if (!is_numeric(self.coded_height)) show_error($"{_where} :: self.coded_height expected number", true);
        buffer_write(_buffer, buffer_s32, self.coded_height);

        // field: rotation, type: Int32
        if (!is_numeric(self.rotation)) show_error($"{_where} :: self.rotation expected number", true);
        buffer_write(_buffer, buffer_s32, self.rotation);

        // field: frame_rate, type: Float64
        if (!is_numeric(self.frame_rate)) show_error($"{_where} :: self.frame_rate expected number", true);
        buffer_write(_buffer, buffer_f64, self.frame_rate);

        // field: video_codec, type: String
        if (!is_string(self.video_codec)) show_error($"{_where} :: self.video_codec expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.video_codec));
        buffer_write(_buffer, buffer_string, self.video_codec);

        // field: video_profile, type: String
        if (!is_string(self.video_profile)) show_error($"{_where} :: self.video_profile expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.video_profile));
        buffer_write(_buffer, buffer_string, self.video_profile);

        // field: video_bit_rate, type: Int32
        if (!is_numeric(self.video_bit_rate)) show_error($"{_where} :: self.video_bit_rate expected number", true);
        buffer_write(_buffer, buffer_s32, self.video_bit_rate);

        // field: pixel_format, type: String
        if (!is_string(self.pixel_format)) show_error($"{_where} :: self.pixel_format expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.pixel_format));
        buffer_write(_buffer, buffer_string, self.pixel_format);

        // field: bit_depth, type: Int32
        if (!is_numeric(self.bit_depth)) show_error($"{_where} :: self.bit_depth expected number", true);
        buffer_write(_buffer, buffer_s32, self.bit_depth);

        // field: has_alpha, type: Bool
        if (!is_bool(self.has_alpha)) show_error($"{_where} :: self.has_alpha expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_alpha);

        // field: is_hdr, type: Bool
        if (!is_bool(self.is_hdr)) show_error($"{_where} :: self.is_hdr expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_hdr);

        // field: audio_tracks, type: struct FFmpegAudioTrack[]
        if (!is_array(self.audio_tracks)) show_error($"{_where} :: self.audio_tracks expected array", true);
        var __length__ = array_length(self.audio_tracks);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.audio_tracks[_i].__uid != 3840258257) show_error($"{_where} :: self.audio_tracks[_i] expected FFmpegAudioTrack", true);
            __FFmpegAudioTrack_encode(self.audio_tracks[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: tags, type: struct FFmpegTag[]
        if (!is_array(self.tags)) show_error($"{_where} :: self.tags expected array", true);
        var __length__ = array_length(self.tags);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.tags[_i].__uid != 717519336) show_error($"{_where} :: self.tags[_i] expected FFmpegTag", true);
            __FFmpegTag_encode(self.tags[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: chapters, type: struct FFmpegChapter[]
        if (!is_array(self.chapters)) show_error($"{_where} :: self.chapters expected array", true);
        var __length__ = array_length(self.chapters);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.chapters[_i].__uid != 1783067245) show_error($"{_where} :: self.chapters[_i] expected FFmpegChapter", true);
            __FFmpegChapter_encode(self.chapters[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __FFmpegMediaInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegMediaInfo}
 * @ignore
 */
function __FFmpegMediaInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegMediaInfo();
    with (_inst)
    {
        // field: format, type: String
        buffer_read(_buffer, buffer_u32);
        self.format = buffer_read(_buffer, buffer_string);

        // field: duration, type: Float64
        self.duration = buffer_read(_buffer, buffer_f64);

        // field: bit_rate, type: Int32
        self.bit_rate = buffer_read(_buffer, buffer_s32);

        // field: seekable, type: Bool
        self.seekable = bool(buffer_read(_buffer, buffer_bool));

        // field: has_video, type: Bool
        self.has_video = bool(buffer_read(_buffer, buffer_bool));

        // field: has_audio, type: Bool
        self.has_audio = bool(buffer_read(_buffer, buffer_bool));

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: coded_width, type: Int32
        self.coded_width = buffer_read(_buffer, buffer_s32);

        // field: coded_height, type: Int32
        self.coded_height = buffer_read(_buffer, buffer_s32);

        // field: rotation, type: Int32
        self.rotation = buffer_read(_buffer, buffer_s32);

        // field: frame_rate, type: Float64
        self.frame_rate = buffer_read(_buffer, buffer_f64);

        // field: video_codec, type: String
        buffer_read(_buffer, buffer_u32);
        self.video_codec = buffer_read(_buffer, buffer_string);

        // field: video_profile, type: String
        buffer_read(_buffer, buffer_u32);
        self.video_profile = buffer_read(_buffer, buffer_string);

        // field: video_bit_rate, type: Int32
        self.video_bit_rate = buffer_read(_buffer, buffer_s32);

        // field: pixel_format, type: String
        buffer_read(_buffer, buffer_u32);
        self.pixel_format = buffer_read(_buffer, buffer_string);

        // field: bit_depth, type: Int32
        self.bit_depth = buffer_read(_buffer, buffer_s32);

        // field: has_alpha, type: Bool
        self.has_alpha = bool(buffer_read(_buffer, buffer_bool));

        // field: is_hdr, type: Bool
        self.is_hdr = bool(buffer_read(_buffer, buffer_bool));

        // field: audio_tracks, type: struct FFmpegAudioTrack[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.audio_tracks = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.audio_tracks[_i] = __FFmpegAudioTrack_decode(_buffer, buffer_tell(_buffer));
        }

        // field: tags, type: struct FFmpegTag[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.tags = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.tags[_i] = __FFmpegTag_decode(_buffer, buffer_tell(_buffer));
        }

        // field: chapters, type: struct FFmpegChapter[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.chapters = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.chapters[_i] = __FFmpegChapter_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __FFmpegPlayerEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegPlayerEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegPlayerEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: player, type: Int32
        if (!is_numeric(self.player)) show_error($"{_where} :: self.player expected number", true);
        buffer_write(_buffer, buffer_s32, self.player);

        // field: type, type: enum FFmpegPlayerEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: position, type: Float64
        if (!is_numeric(self.position)) show_error($"{_where} :: self.position expected number", true);
        buffer_write(_buffer, buffer_f64, self.position);

        // field: info, type: optional<struct FFmpegMediaInfo>
        if (is_undefined(self.info))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (self.info.__uid != 1756064144) show_error($"{_where} :: self.info expected FFmpegMediaInfo", true);
            __FFmpegMediaInfo_encode(self.info, _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __FFmpegPlayerEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegPlayerEvent}
 * @ignore
 */
function __FFmpegPlayerEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegPlayerEvent();
    with (_inst)
    {
        // field: player, type: Int32
        self.player = buffer_read(_buffer, buffer_s32);

        // field: type, type: enum FFmpegPlayerEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: position, type: Float64
        self.position = buffer_read(_buffer, buffer_f64);

        // field: info, type: optional<struct FFmpegMediaInfo>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.info = __FFmpegMediaInfo_decode(_buffer, buffer_tell(_buffer));
        }
        else
        {
            self.info = undefined;
        }

    }

    return _inst;
}

/**
 * @func __FFmpegProbeResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.FFmpegProbeResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __FFmpegProbeResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: info, type: optional<struct FFmpegMediaInfo>
        if (is_undefined(self.info))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (self.info.__uid != 1756064144) show_error($"{_where} :: self.info expected FFmpegMediaInfo", true);
            __FFmpegMediaInfo_encode(self.info, _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __FFmpegProbeResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.FFmpegProbeResult}
 * @ignore
 */
function __FFmpegProbeResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new FFmpegProbeResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: info, type: optional<struct FFmpegMediaInfo>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.info = __FFmpegMediaInfo_decode(_buffer, buffer_tell(_buffer));
        }
        else
        {
            self.info = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function ffmpeg_is_supported (no wrapper is required)


// Skipping function ffmpeg_get_version (no wrapper is required)


// Skipping function ffmpeg_get_license (no wrapper is required)


// Skipping function ffmpeg_get_configuration (no wrapper is required)


// Skipping function ffmpeg_last_error (no wrapper is required)


// Skipping function ffmpeg_set_log_level (no wrapper is required)


// Skipping function ffmpeg_set_folders (no wrapper is required)


// Skipping function ffmpeg_shutdown (no wrapper is required)


// Skipping function ffmpeg_get_open_count (no wrapper is required)


// Skipping function ffmpeg_find_video_encoder (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {String} _name
 * @returns {String}
 */
function ffmpeg_memory_file_create(_buffer, _offset, _size, _name)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return "";

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    var __return_value__ = __ffmpeg_memory_file_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ffmpeg_memory_file_free (no wrapper is required)


/**
 * @param {String} _path
 * @param {Struct.FFmpegPlayerOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function ffmpeg_player_open(_path, _options, _callback)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __dispatcher__ = __GMFFmpeg_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _options, type: optional<struct FFmpegPlayerOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3066782653) show_error($"{_GMFUNCTION_} :: _options expected FFmpegPlayerOptions", true);
        __FFmpegPlayerOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ffmpeg_player_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ffmpeg_player_close (no wrapper is required)


// Skipping function ffmpeg_player_play (no wrapper is required)


// Skipping function ffmpeg_player_pause (no wrapper is required)


// Skipping function ffmpeg_player_get_state (no wrapper is required)


// Skipping function ffmpeg_player_seek (no wrapper is required)


// Skipping function ffmpeg_player_step (no wrapper is required)


// Skipping function ffmpeg_player_get_position (no wrapper is required)


// Skipping function ffmpeg_player_get_duration (no wrapper is required)


// Skipping function ffmpeg_player_set_playback_rate (no wrapper is required)


// Skipping function ffmpeg_player_get_playback_rate (no wrapper is required)


// Skipping function ffmpeg_player_set_loop (no wrapper is required)


// Skipping function ffmpeg_player_get_loop (no wrapper is required)


// Skipping function ffmpeg_player_set_volume (no wrapper is required)


// Skipping function ffmpeg_player_get_volume (no wrapper is required)


/**
 * @param {Real} _player
 * @returns {Struct.FFmpegMediaInfo}
 */
function ffmpeg_player_get_info(_player)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ffmpeg_player_get_info(_player, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FFmpegMediaInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _player
 * @returns {Struct.FFmpegPlayerStats}
 */
function ffmpeg_player_get_stats(_player)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ffmpeg_player_get_stats(_player, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FFmpegPlayerStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function ffmpeg_player_update (no wrapper is required)


/**
 * @param {Real} _player
 * @returns {Struct.FFmpegFrameInfo}
 */
function ffmpeg_player_get_frame_info(_player)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ffmpeg_player_get_frame_info(_player, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FFmpegFrameInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _player
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ffmpeg_player_read_frame(_player, _buffer, _offset)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _player, type: Int32
    if (!is_numeric(_player)) show_error($"{_GMFUNCTION_} :: _player expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _player);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ffmpeg_player_read_frame(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _player
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @returns {Real}
 */
function ffmpeg_player_read_frame_rgba(_player, _buffer, _offset, _width, _height)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _player, type: Int32
    if (!is_numeric(_player)) show_error($"{_GMFUNCTION_} :: _player expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _player);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    var __return_value__ = __ffmpeg_player_read_frame_rgba(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _path
 * @param {Function} _callback
 * @returns {Real}
 */
function ffmpeg_probe(_path, _callback)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __dispatcher__ = __GMFFmpeg_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ffmpeg_probe(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _path
 * @param {Real} _seconds
 * @param {Real} _max_width
 * @param {Real} _max_height
 * @param {Function} _callback
 * @returns {Real}
 */
function ffmpeg_thumbnail(_path, _seconds, _max_width, _max_height, _callback)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __dispatcher__ = __GMFFmpeg_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _seconds, type: Float64
    if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seconds);

    // param: _max_width, type: Int32
    if (!is_numeric(_max_width)) show_error($"{_GMFUNCTION_} :: _max_width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_width);

    // param: _max_height, type: Int32
    if (!is_numeric(_max_height)) show_error($"{_GMFUNCTION_} :: _max_height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _max_height);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ffmpeg_thumbnail(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _image
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ffmpeg_image_read(_image, _buffer, _offset)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _image, type: Int32
    if (!is_numeric(_image)) show_error($"{_GMFUNCTION_} :: _image expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _image);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ffmpeg_image_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ffmpeg_image_free (no wrapper is required)


/**
 * @param {String} _path
 * @param {Real} _sample_rate
 * @param {Real} _channels
 * @param {Function} _callback
 * @returns {Real}
 */
function ffmpeg_audio_clip_load(_path, _sample_rate, _channels, _callback)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __dispatcher__ = __GMFFmpeg_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ffmpeg_audio_clip_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _clip
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function ffmpeg_audio_clip_read(_clip, _buffer, _offset)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _clip, type: Int32
    if (!is_numeric(_clip)) show_error($"{_GMFUNCTION_} :: _clip expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _clip);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __ffmpeg_audio_clip_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ffmpeg_audio_clip_free (no wrapper is required)


/**
 * @param {String} _path
 * @param {Real} _width
 * @param {Real} _height
 * @param {Struct.FFmpegRecorderOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function ffmpeg_recorder_start(_path, _width, _height, _options, _callback)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __dispatcher__ = __GMFFmpeg_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _options, type: optional<struct FFmpegRecorderOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2982711120) show_error($"{_GMFUNCTION_} :: _options expected FFmpegRecorderOptions", true);
        __FFmpegRecorderOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __ffmpeg_recorder_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function ffmpeg_recorder_finish (no wrapper is required)


// Skipping function ffmpeg_recorder_cancel (no wrapper is required)


// Skipping function ffmpeg_recorder_is_open (no wrapper is required)


// Skipping function ffmpeg_recorder_set_paused (no wrapper is required)


// Skipping function ffmpeg_recorder_is_frame_due (no wrapper is required)


// Skipping function ffmpeg_recorder_get_pixel_format (no wrapper is required)


// Skipping function ffmpeg_recorder_get_width (no wrapper is required)


// Skipping function ffmpeg_recorder_get_height (no wrapper is required)


/**
 * @param {Real} _recorder
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _pixel_format
 * @returns {Real}
 */
function ffmpeg_recorder_add_frame(_recorder, _buffer, _offset, _pixel_format)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _recorder, type: Int32
    if (!is_numeric(_recorder)) show_error($"{_GMFUNCTION_} :: _recorder expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _recorder);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _pixel_format, type: Int32
    if (!is_numeric(_pixel_format)) show_error($"{_GMFUNCTION_} :: _pixel_format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _pixel_format);

    var __return_value__ = __ffmpeg_recorder_add_frame(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _recorder
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {Real} _sample_format
 * @param {Real} _sample_rate
 * @param {Real} _channels
 * @returns {Real}
 */
function ffmpeg_recorder_add_audio(_recorder, _buffer, _offset, _bytes, _sample_format, _sample_rate, _channels)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _recorder, type: Int32
    if (!is_numeric(_recorder)) show_error($"{_GMFUNCTION_} :: _recorder expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _recorder);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _bytes, type: Int32
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _bytes);

    // param: _sample_format, type: Int32
    if (!is_numeric(_sample_format)) show_error($"{_GMFUNCTION_} :: _sample_format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_format);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    var __return_value__ = __ffmpeg_recorder_add_audio(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _recorder
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {Real} _sample_format
 * @param {Real} _sample_rate
 * @param {Real} _channels
 * @param {Real} _gain
 * @param {Real} _delay
 * @returns {Real}
 */
function ffmpeg_recorder_mix_audio(_recorder, _buffer, _offset, _bytes, _sample_format, _sample_rate, _channels, _gain, _delay)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return FFmpegError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _recorder, type: Int32
    if (!is_numeric(_recorder)) show_error($"{_GMFUNCTION_} :: _recorder expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _recorder);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMFFmpeg_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _bytes, type: Int32
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _bytes);

    // param: _sample_format, type: Int32
    if (!is_numeric(_sample_format)) show_error($"{_GMFUNCTION_} :: _sample_format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_format);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _gain, type: Float64
    if (!is_numeric(_gain)) show_error($"{_GMFUNCTION_} :: _gain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _gain);

    // param: _delay, type: Float64
    if (!is_numeric(_delay)) show_error($"{_GMFUNCTION_} :: _delay expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _delay);

    var __return_value__ = __ffmpeg_recorder_mix_audio(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _recorder
 * @returns {Struct.FFmpegRecorderStats}
 */
function ffmpeg_recorder_get_stats(_recorder)
{
    var __available__ = __GMFFmpeg_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __ffmpeg_recorder_get_stats(_recorder, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __FFmpegRecorderStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/// @ignore
function __GMFFmpeg_get_decoders()
{
    static __decoders__ = [
        __FFmpegTag_decode,
        __FFmpegChapter_decode,
        __FFmpegAudioTrack_decode,
        __FFmpegPlayerOptions_decode,
        __FFmpegFrameInfo_decode,
        __FFmpegPlayerStats_decode,
        __FFmpegRecorderOptions_decode,
        __FFmpegRecorderEvent_decode,
        __FFmpegRecorderStats_decode,
        __FFmpegThumbnailResult_decode,
        __FFmpegAudioClipResult_decode,
        __FFmpegMediaInfo_decode,
        __FFmpegPlayerEvent_decode,
        __FFmpegProbeResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMFFmpeg_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMFFmpeg_invocation_handler, __GMFFmpeg_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMFFmpeg_is_available()
{
    static __available__ = (os_browser == browser_not_a_browser && extension_exists("GMFFmpeg"));
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export FFmpegError, FFmpegPlayerState, FFmpegPlayerEventType, FFmpegRecorderEventType, FFmpegHardware, FFmpegVideoCodec, FFmpegAudioCodec, FFmpegAudioCapture, FFmpegPixelFormat, FFmpegSampleFormat, FFmpegTag, FFmpegChapter, FFmpegAudioTrack, FFmpegPlayerOptions, FFmpegFrameInfo, FFmpegPlayerStats, FFmpegRecorderOptions, FFmpegRecorderEvent, FFmpegRecorderStats, FFmpegThumbnailResult, FFmpegAudioClipResult, FFmpegMediaInfo, FFmpegPlayerEvent, FFmpegProbeResult, ffmpeg_memory_file_create, ffmpeg_player_open, ffmpeg_player_get_info, ffmpeg_player_get_stats, ffmpeg_player_get_frame_info, ffmpeg_player_read_frame, ffmpeg_player_read_frame_rgba, ffmpeg_probe, ffmpeg_thumbnail, ffmpeg_image_read, ffmpeg_audio_clip_load, ffmpeg_audio_clip_read, ffmpeg_recorder_start, ffmpeg_recorder_add_frame, ffmpeg_recorder_add_audio, ffmpeg_recorder_mix_audio, ffmpeg_recorder_get_stats
