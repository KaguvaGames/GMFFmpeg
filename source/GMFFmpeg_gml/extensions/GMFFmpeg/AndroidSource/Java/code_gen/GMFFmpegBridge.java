package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMFFmpegBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMFFmpeg");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMFFmpeg_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMFFmpeg_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_is_supported();
    public static native String __EXT_JNI__ffmpeg_get_version();
    public static native String __EXT_JNI__ffmpeg_get_license();
    public static native String __EXT_JNI__ffmpeg_get_configuration();
    public static native String __EXT_JNI__ffmpeg_last_error();
    public static native double __EXT_JNI__ffmpeg_set_log_level(double level);
    public static native double __EXT_JNI__ffmpeg_set_folders(String save_folder, String included_folder);
    public static native double __EXT_JNI__ffmpeg_shutdown();
    public static native double __EXT_JNI__ffmpeg_get_open_count();
    public static native String __EXT_JNI__ffmpeg_find_video_encoder(double codec, double hardware);
    public static native String __EXT_JNI__ffmpeg_memory_file_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_memory_file_free(String path);
    public static native double __EXT_JNI__ffmpeg_player_open(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_player_close(double player);
    public static native double __EXT_JNI__ffmpeg_player_play(double player);
    public static native double __EXT_JNI__ffmpeg_player_pause(double player);
    public static native double __EXT_JNI__ffmpeg_player_get_state(double player);
    public static native double __EXT_JNI__ffmpeg_player_seek(double player, double seconds, double accurate);
    public static native double __EXT_JNI__ffmpeg_player_step(double player);
    public static native double __EXT_JNI__ffmpeg_player_get_position(double player);
    public static native double __EXT_JNI__ffmpeg_player_get_duration(double player);
    public static native double __EXT_JNI__ffmpeg_player_set_playback_rate(double player, double rate);
    public static native double __EXT_JNI__ffmpeg_player_get_playback_rate(double player);
    public static native double __EXT_JNI__ffmpeg_player_set_loop(double player, double loop);
    public static native double __EXT_JNI__ffmpeg_player_get_loop(double player);
    public static native double __EXT_JNI__ffmpeg_player_set_volume(double player, double volume);
    public static native double __EXT_JNI__ffmpeg_player_get_volume(double player);
    public static native double __EXT_JNI__ffmpeg_player_get_info(double player, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__ffmpeg_player_get_stats(double player, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__ffmpeg_player_update(double player);
    public static native double __EXT_JNI__ffmpeg_player_get_frame_info(double player, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__ffmpeg_player_read_frame(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_player_read_frame_rgba(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_probe(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_thumbnail(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_image_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_image_free(double image);
    public static native double __EXT_JNI__ffmpeg_audio_clip_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_audio_clip_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_audio_clip_free(double clip);
    public static native double __EXT_JNI__ffmpeg_recorder_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_recorder_finish(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_cancel(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_is_open(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_set_paused(double recorder, double paused);
    public static native double __EXT_JNI__ffmpeg_recorder_is_frame_due(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_get_pixel_format(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_get_width(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_get_height(double recorder);
    public static native double __EXT_JNI__ffmpeg_recorder_add_frame(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_recorder_add_audio(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_recorder_mix_audio(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__ffmpeg_recorder_get_stats(double recorder, ByteBuffer __ret_buffer, double __ret_buffer_length);
}