/**
 * @function_partial ffmpeg_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ffmpeg_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_get_license
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_get_configuration
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_set_log_level
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_set_folders
 * @param {String} save_folder
 * @param {String} included_folder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_shutdown
 * @function_end
 */

/**
 * @function_partial ffmpeg_get_open_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_find_video_encoder
 * @param {Real} codec
 * @param {Real} hardware
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_memory_file_create
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {String} name
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial ffmpeg_memory_file_free
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_open
 * @param {String} path
 * @param {Struct.FFmpegPlayerOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_close
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_play
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_pause
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_state
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_seek
 * @param {Real} player
 * @param {Real} seconds
 * @param {Bool} accurate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_step
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_position
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_duration
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_set_playback_rate
 * @param {Real} player
 * @param {Real} rate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_playback_rate
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_set_loop
 * @param {Real} player
 * @param {Bool} loop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_loop
 * @param {Real} player
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_set_volume
 * @param {Real} player
 * @param {Real} volume
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_volume
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_info
 * @param {Real} player
 * @returns {Struct.FFmpegMediaInfo}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_stats
 * @param {Real} player
 * @returns {Struct.FFmpegPlayerStats}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_update
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_get_frame_info
 * @param {Real} player
 * @returns {Struct.FFmpegFrameInfo}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_read_frame
 * @param {Real} player
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_player_read_frame_rgba
 * @param {Real} player
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_probe
 * @param {String} path
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_thumbnail
 * @param {String} path
 * @param {Real} seconds
 * @param {Real} max_width
 * @param {Real} max_height
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_image_read
 * @param {Real} image
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_image_free
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_audio_clip_load
 * @param {String} path
 * @param {Real} sample_rate
 * @param {Real} channels
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_audio_clip_read
 * @param {Real} clip
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_audio_clip_free
 * @param {Real} clip
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_start
 * @param {String} path
 * @param {Real} width
 * @param {Real} height
 * @param {Struct.FFmpegRecorderOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_finish
 * @param {Real} recorder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_cancel
 * @param {Real} recorder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_is_open
 * @param {Real} recorder
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_set_paused
 * @param {Real} recorder
 * @param {Bool} paused
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_is_frame_due
 * @param {Real} recorder
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_get_pixel_format
 * @param {Real} recorder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_get_width
 * @param {Real} recorder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_get_height
 * @param {Real} recorder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_add_frame
 * @param {Real} recorder
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} pixel_format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_add_audio
 * @param {Real} recorder
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {Real} sample_format
 * @param {Real} sample_rate
 * @param {Real} channels
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_mix_audio
 * @param {Real} recorder
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {Real} sample_format
 * @param {Real} sample_rate
 * @param {Real} channels
 * @param {Real} gain
 * @param {Real} delay
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial ffmpeg_recorder_get_stats
 * @param {Real} recorder
 * @returns {Struct.FFmpegRecorderStats}
 * @function_end
 */

/**
 * @struct_partial FFmpegTag
 * @member {String} key
 * @member {String} text
 * @struct_end
 */

/**
 * @struct_partial FFmpegChapter
 * @member {String} title
 * @member {Real} start_time
 * @member {Real} end_time
 * @struct_end
 */

/**
 * @struct_partial FFmpegAudioTrack
 * @member {String} codec
 * @member {Real} sample_rate
 * @member {Real} channels
 * @member {Real} bit_rate
 * @member {String} language
 * @member {String} title
 * @struct_end
 */

/**
 * @struct_partial FFmpegPlayerOptions
 * @member {Bool} [autoplay]
 * @member {Bool} [loop]
 * @member {Real} [volume]
 * @member {Real} [playback_rate]
 * @member {Real} [start_time]
 * @member {Enum.FFmpegHardware} [hardware]
 * @member {Bool} [video]
 * @member {Bool} [audio]
 * @member {Real} [audio_track]
 * @member {Real} [buffer_frames]
 * @member {Real} [network_timeout]
 * @member {String} [http_headers]
 * @struct_end
 */

/**
 * @struct_partial FFmpegFrameInfo
 * @member {Enum.FFmpegPixelFormat} pixel_format
 * @member {Real} width
 * @member {Real} height
 * @member {Real} packed_width
 * @member {Real} packed_height
 * @member {Real} bytes
 * @member {Real} rotation
 * @member {Real} time
 * @member {Real} serial
 * @member {Real} y_offset
 * @member {Real} y_scale
 * @member {Real} r_v
 * @member {Real} g_u
 * @member {Real} g_v
 * @member {Real} b_u
 * @struct_end
 */

/**
 * @struct_partial FFmpegPlayerStats
 * @member {String} video_decoder
 * @member {String} audio_decoder
 * @member {String} hardware
 * @member {Real} frames_decoded
 * @member {Real} frames_shown
 * @member {Real} frames_dropped
 * @member {Real} frames_queued
 * @member {Real} audio_queued
 * @member {Real} audio_underruns
 * @member {Real} sync_offset
 * @member {Real} decode_ms
 * @struct_end
 */

/**
 * @struct_partial FFmpegRecorderOptions
 * @member {Real} [frame_rate]
 * @member {Enum.FFmpegVideoCodec} [video_codec]
 * @member {Real} [video_bitrate]
 * @member {Real} [keyframe_interval]
 * @member {Enum.FFmpegHardware} [hardware]
 * @member {Bool} [alpha]
 * @member {Enum.FFmpegAudioCodec} [audio_codec]
 * @member {Bool} [audio]
 * @member {Enum.FFmpegAudioCapture} [audio_capture]
 * @member {Real} [audio_bitrate]
 * @member {Real} [sample_rate]
 * @member {Real} [channels]
 * @member {Bool} [realtime]
 * @member {Real} [queue_frames]
 * @member {String} [title]
 * @member {Bool} [gif_local_palettes]
 * @struct_end
 */

/**
 * @struct_partial FFmpegRecorderEvent
 * @member {Real} recorder
 * @member {Enum.FFmpegRecorderEventType} type
 * @member {Real} error
 * @member {String} message
 * @member {String} path
 * @member {String} video_encoder
 * @member {String} audio_encoder
 * @member {Bool} hardware
 * @member {Real} frames
 * @member {Real} duration
 * @member {Real} bytes
 * @struct_end
 */

/**
 * @struct_partial FFmpegRecorderStats
 * @member {Real} time
 * @member {Real} frames
 * @member {Real} frames_queued
 * @member {Real} frames_dropped
 * @member {Real} bytes
 * @member {Real} encode_ms
 * @struct_end
 */

/**
 * @struct_partial FFmpegThumbnailResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} path
 * @member {Real} image
 * @member {Real} width
 * @member {Real} height
 * @member {Real} time
 * @struct_end
 */

/**
 * @struct_partial FFmpegAudioClipResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} path
 * @member {Real} clip
 * @member {Real} sample_rate
 * @member {Real} channels
 * @member {Real} bytes
 * @member {Real} duration
 * @struct_end
 */

/**
 * @struct_partial FFmpegMediaInfo
 * @member {String} format
 * @member {Real} duration
 * @member {Real} bit_rate
 * @member {Bool} seekable
 * @member {Bool} has_video
 * @member {Bool} has_audio
 * @member {Real} width
 * @member {Real} height
 * @member {Real} coded_width
 * @member {Real} coded_height
 * @member {Real} rotation
 * @member {Real} frame_rate
 * @member {String} video_codec
 * @member {String} video_profile
 * @member {Real} video_bit_rate
 * @member {String} pixel_format
 * @member {Real} bit_depth
 * @member {Bool} has_alpha
 * @member {Bool} is_hdr
 * @member {Array[Struct.FFmpegAudioTrack]} audio_tracks
 * @member {Array[Struct.FFmpegTag]} tags
 * @member {Array[Struct.FFmpegChapter]} chapters
 * @struct_end
 */

/**
 * @struct_partial FFmpegPlayerEvent
 * @member {Real} player
 * @member {Enum.FFmpegPlayerEventType} type
 * @member {Real} error
 * @member {String} message
 * @member {Real} position
 * @member {Struct.FFmpegMediaInfo} [info]
 * @struct_end
 */

/**
 * @struct_partial FFmpegProbeResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {String} path
 * @member {Struct.FFmpegMediaInfo} [info]
 * @struct_end
 */

/**
 * @enum_partial FFmpegError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member NotFound
 * @member OpenFailed
 * @member UnsupportedFormat
 * @member DecodeFailed
 * @member EncoderUnavailable
 * @member EncodeFailed
 * @member WriteFailed
 * @member NotReady
 * @member Busy
 * @member BufferTooSmall
 * @member NoVideo
 * @member NoAudio
 * @member NotSeekable
 * @member Cancelled
 * @member AudioDeviceFailed
 * @member Unsupported
 * @member Network
 * @enum_end
 */

/**
 * @enum_partial FFmpegPlayerState
 * @member Closed
 * @member Opening
 * @member Paused
 * @member Playing
 * @member Buffering
 * @member Ended
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial FFmpegPlayerEventType
 * @member Opened
 * @member Ended
 * @member Looped
 * @member Seeked
 * @member BufferingStart
 * @member BufferingEnd
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial FFmpegRecorderEventType
 * @member Started
 * @member Finished
 * @member Cancelled
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial FFmpegHardware
 * @member Auto
 * @member Off
 * @member Only
 * @enum_end
 */

/**
 * @enum_partial FFmpegVideoCodec
 * @member Auto
 * @member None
 * @member H264
 * @member HEVC
 * @member AV1
 * @member VP9
 * @member VP8
 * @member MPEG4
 * @member MJPEG
 * @member GIF
 * @enum_end
 */

/**
 * @enum_partial FFmpegAudioCodec
 * @member Auto
 * @member None
 * @member AAC
 * @member Opus
 * @member FLAC
 * @member PCM
 * @enum_end
 */

/**
 * @enum_partial FFmpegAudioCapture
 * @member None
 * @member Game
 * @member Microphone
 * @enum_end
 */

/**
 * @enum_partial FFmpegPixelFormat
 * @member Rgba
 * @member PackedI420
 * @member PackedNv12
 * @member PackedI420Alpha
 * @enum_end
 */

/**
 * @enum_partial FFmpegSampleFormat
 * @member S16
 * @member F32
 * @enum_end
 */

