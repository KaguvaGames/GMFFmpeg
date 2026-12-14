// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMFFmpegInternal_native.h"
#include "GMFFmpegInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFFmpeg_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFFmpeg_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__ffmpeg_is_supported()
{
    auto&& __result = ffmpeg_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_get_version()
{
    static std::string __result;
    __result = ffmpeg_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_get_license()
{
    static std::string __result;
    __result = ffmpeg_get_license();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_get_configuration()
{
    static std::string __result;
    __result = ffmpeg_get_configuration();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_last_error()
{
    static std::string __result;
    __result = ffmpeg_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ffmpeg_set_log_level(double level)
{
    auto&& __result = ffmpeg_set_log_level(static_cast<std::int32_t>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_set_folders(char* save_folder, char* included_folder)
{
    auto&& __result = ffmpeg_set_folders(save_folder, included_folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_shutdown()
{
    ffmpeg_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__ffmpeg_get_open_count()
{
    auto&& __result = ffmpeg_get_open_count();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_find_video_encoder(double codec, double hardware)
{
    static std::string __result;
    __result = ffmpeg_find_video_encoder(static_cast<std::int32_t>(codec), static_cast<std::int32_t>(hardware));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__ffmpeg_memory_file_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    static std::string __result;
    __result = ffmpeg_memory_file_create(buffer, offset, size, name);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__ffmpeg_memory_file_free(char* path)
{
    auto&& __result = ffmpeg_memory_file_free(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct FFmpegPlayerOptions>
    std::optional<gm_structs::FFmpegPlayerOptions> options = gm::wire::codec::readOptional<gm_structs::FFmpegPlayerOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ffmpeg_player_open(path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_close(double player)
{
    auto&& __result = ffmpeg_player_close(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_play(double player)
{
    auto&& __result = ffmpeg_player_play(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_pause(double player)
{
    auto&& __result = ffmpeg_player_pause(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_state(double player)
{
    auto&& __result = ffmpeg_player_get_state(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_seek(double player, double seconds, double accurate)
{
    auto&& __result = ffmpeg_player_seek(static_cast<std::int32_t>(player), static_cast<double>(seconds), static_cast<bool>(accurate));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_step(double player)
{
    auto&& __result = ffmpeg_player_step(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_position(double player)
{
    auto&& __result = ffmpeg_player_get_position(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_duration(double player)
{
    auto&& __result = ffmpeg_player_get_duration(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_playback_rate(double player, double rate)
{
    auto&& __result = ffmpeg_player_set_playback_rate(static_cast<std::int32_t>(player), static_cast<double>(rate));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_playback_rate(double player)
{
    auto&& __result = ffmpeg_player_get_playback_rate(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_loop(double player, double loop)
{
    auto&& __result = ffmpeg_player_set_loop(static_cast<std::int32_t>(player), static_cast<bool>(loop));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_loop(double player)
{
    auto&& __result = ffmpeg_player_get_loop(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_volume(double player, double volume)
{
    auto&& __result = ffmpeg_player_set_volume(static_cast<std::int32_t>(player), static_cast<double>(volume));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_volume(double player)
{
    auto&& __result = ffmpeg_player_get_volume(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_info(double player, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ffmpeg_player_get_info(static_cast<std::int32_t>(player));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FFmpegMediaInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_stats(double player, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ffmpeg_player_get_stats(static_cast<std::int32_t>(player));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FFmpegPlayerStats>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_update(double player)
{
    auto&& __result = ffmpeg_player_update(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_frame_info(double player, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ffmpeg_player_get_frame_info(static_cast<std::int32_t>(player));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FFmpegFrameInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_read_frame(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: player, type: Int32
    std::int32_t player = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_player_read_frame(player, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_player_read_frame_rgba(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: player, type: Int32
    std::int32_t player = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_player_read_frame_rgba(player, buffer, offset, width, height);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_probe(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ffmpeg_probe(path, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_thumbnail(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: seconds, type: Float64
    double seconds = gm::wire::codec::readValue<double>(__br);

    // field: max_width, type: Int32
    std::int32_t max_width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: max_height, type: Int32
    std::int32_t max_height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ffmpeg_thumbnail(path, seconds, max_width, max_height, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_image_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: image, type: Int32
    std::int32_t image = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_image_read(image, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_image_free(double image)
{
    auto&& __result = ffmpeg_image_free(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ffmpeg_audio_clip_load(path, sample_rate, channels, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: clip, type: Int32
    std::int32_t clip = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_audio_clip_read(clip, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_free(double clip)
{
    auto&& __result = ffmpeg_audio_clip_free(static_cast<std::int32_t>(clip));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct FFmpegRecorderOptions>
    std::optional<gm_structs::FFmpegRecorderOptions> options = gm::wire::codec::readOptional<gm_structs::FFmpegRecorderOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = ffmpeg_recorder_start(path, width, height, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_finish(double recorder)
{
    auto&& __result = ffmpeg_recorder_finish(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_cancel(double recorder)
{
    auto&& __result = ffmpeg_recorder_cancel(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_is_open(double recorder)
{
    auto&& __result = ffmpeg_recorder_is_open(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_set_paused(double recorder, double paused)
{
    auto&& __result = ffmpeg_recorder_set_paused(static_cast<std::int32_t>(recorder), static_cast<bool>(paused));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_is_frame_due(double recorder)
{
    auto&& __result = ffmpeg_recorder_is_frame_due(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_pixel_format(double recorder)
{
    auto&& __result = ffmpeg_recorder_get_pixel_format(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_width(double recorder)
{
    auto&& __result = ffmpeg_recorder_get_width(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_height(double recorder)
{
    auto&& __result = ffmpeg_recorder_get_height(static_cast<std::int32_t>(recorder));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_add_frame(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: recorder, type: Int32
    std::int32_t recorder = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: pixel_format, type: Int32
    std::int32_t pixel_format = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_recorder_add_frame(recorder, buffer, offset, pixel_format);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_add_audio(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: recorder, type: Int32
    std::int32_t recorder = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: bytes, type: Int32
    std::int32_t bytes = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_format, type: Int32
    std::int32_t sample_format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = ffmpeg_recorder_add_audio(recorder, buffer, offset, bytes, sample_format, sample_rate, channels);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_mix_audio(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: recorder, type: Int32
    std::int32_t recorder = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: bytes, type: Int32
    std::int32_t bytes = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_format, type: Int32
    std::int32_t sample_format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: gain, type: Float64
    double gain = gm::wire::codec::readValue<double>(__br);

    // field: delay, type: Float64
    double delay = gm::wire::codec::readValue<double>(__br);

    auto&& __result = ffmpeg_recorder_mix_audio(recorder, buffer, offset, bytes, sample_format, sample_rate, channels, gain, delay);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_stats(double recorder, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = ffmpeg_recorder_get_stats(static_cast<std::int32_t>(recorder));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct FFmpegRecorderStats>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

