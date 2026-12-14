package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMFFmpegBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMFFmpegInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMFFmpeg_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMFFmpeg_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMFFmpeg_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMFFmpeg_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_is_supported()
    {
        return __EXT_JNI__ffmpeg_is_supported();
    }
    public String __EXT_NATIVE__ffmpeg_get_version()
    {
        return __EXT_JNI__ffmpeg_get_version();
    }
    public String __EXT_NATIVE__ffmpeg_get_license()
    {
        return __EXT_JNI__ffmpeg_get_license();
    }
    public String __EXT_NATIVE__ffmpeg_get_configuration()
    {
        return __EXT_JNI__ffmpeg_get_configuration();
    }
    public String __EXT_NATIVE__ffmpeg_last_error()
    {
        return __EXT_JNI__ffmpeg_last_error();
    }
    public double __EXT_NATIVE__ffmpeg_set_log_level(double level)
    {
        return __EXT_JNI__ffmpeg_set_log_level(level);
    }
    public double __EXT_NATIVE__ffmpeg_set_folders(String save_folder, String included_folder)
    {
        return __EXT_JNI__ffmpeg_set_folders(save_folder, included_folder);
    }
    public double __EXT_NATIVE__ffmpeg_shutdown()
    {
        return __EXT_JNI__ffmpeg_shutdown();
    }
    public double __EXT_NATIVE__ffmpeg_get_open_count()
    {
        return __EXT_JNI__ffmpeg_get_open_count();
    }
    public String __EXT_NATIVE__ffmpeg_find_video_encoder(double codec, double hardware)
    {
        return __EXT_JNI__ffmpeg_find_video_encoder(codec, hardware);
    }
    public String __EXT_NATIVE__ffmpeg_memory_file_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_memory_file_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_memory_file_free(String path)
    {
        return __EXT_JNI__ffmpeg_memory_file_free(path);
    }
    public double __EXT_NATIVE__ffmpeg_player_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_open(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_player_close(double player)
    {
        return __EXT_JNI__ffmpeg_player_close(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_play(double player)
    {
        return __EXT_JNI__ffmpeg_player_play(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_pause(double player)
    {
        return __EXT_JNI__ffmpeg_player_pause(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_state(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_state(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_seek(double player, double seconds, double accurate)
    {
        return __EXT_JNI__ffmpeg_player_seek(player, seconds, accurate);
    }
    public double __EXT_NATIVE__ffmpeg_player_step(double player)
    {
        return __EXT_JNI__ffmpeg_player_step(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_position(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_position(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_duration(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_duration(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_set_playback_rate(double player, double rate)
    {
        return __EXT_JNI__ffmpeg_player_set_playback_rate(player, rate);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_playback_rate(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_playback_rate(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_set_loop(double player, double loop)
    {
        return __EXT_JNI__ffmpeg_player_set_loop(player, loop);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_loop(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_loop(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_set_volume(double player, double volume)
    {
        return __EXT_JNI__ffmpeg_player_set_volume(player, volume);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_volume(double player)
    {
        return __EXT_JNI__ffmpeg_player_get_volume(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_info(double player, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_get_info(player, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_stats(double player, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_get_stats(player, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_player_update(double player)
    {
        return __EXT_JNI__ffmpeg_player_update(player);
    }
    public double __EXT_NATIVE__ffmpeg_player_get_frame_info(double player, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_get_frame_info(player, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_player_read_frame(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_read_frame(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_player_read_frame_rgba(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_player_read_frame_rgba(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_probe(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_probe(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_thumbnail(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_thumbnail(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_image_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_image_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_image_free(double image)
    {
        return __EXT_JNI__ffmpeg_image_free(image);
    }
    public double __EXT_NATIVE__ffmpeg_audio_clip_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_audio_clip_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_audio_clip_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_audio_clip_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_audio_clip_free(double clip)
    {
        return __EXT_JNI__ffmpeg_audio_clip_free(clip);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_recorder_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_finish(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_finish(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_cancel(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_cancel(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_is_open(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_is_open(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_set_paused(double recorder, double paused)
    {
        return __EXT_JNI__ffmpeg_recorder_set_paused(recorder, paused);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_is_frame_due(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_is_frame_due(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_get_pixel_format(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_get_pixel_format(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_get_width(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_get_width(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_get_height(double recorder)
    {
        return __EXT_JNI__ffmpeg_recorder_get_height(recorder);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_add_frame(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_recorder_add_frame(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_add_audio(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_recorder_add_audio(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_mix_audio(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__ffmpeg_recorder_mix_audio(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__ffmpeg_recorder_get_stats(double recorder, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__ffmpeg_recorder_get_stats(recorder, __ret_buffer, __ret_buffer_length);
    }
}