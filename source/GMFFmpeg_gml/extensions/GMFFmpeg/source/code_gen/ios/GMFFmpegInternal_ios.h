// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMFFmpegInternal : NSObject
- (double)__EXT_NATIVE__ffmpeg_is_supported;
- (char*)__EXT_NATIVE__ffmpeg_get_version;
- (char*)__EXT_NATIVE__ffmpeg_get_license;
- (char*)__EXT_NATIVE__ffmpeg_get_configuration;
- (char*)__EXT_NATIVE__ffmpeg_last_error;
- (double)__EXT_NATIVE__ffmpeg_set_log_level:(double)level;
- (double)__EXT_NATIVE__ffmpeg_set_folders:(char*)save_folder arg1:(char*)included_folder;
- (double)__EXT_NATIVE__ffmpeg_shutdown;
- (double)__EXT_NATIVE__ffmpeg_get_open_count;
- (char*)__EXT_NATIVE__ffmpeg_find_video_encoder:(double)codec arg1:(double)hardware;
- (char*)__EXT_NATIVE__ffmpeg_memory_file_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_memory_file_free:(char*)path;
- (double)__EXT_NATIVE__ffmpeg_player_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_player_close:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_play:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_pause:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_get_state:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_seek:(double)player arg1:(double)seconds arg2:(double)accurate;
- (double)__EXT_NATIVE__ffmpeg_player_step:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_get_position:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_get_duration:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_set_playback_rate:(double)player arg1:(double)rate;
- (double)__EXT_NATIVE__ffmpeg_player_get_playback_rate:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_set_loop:(double)player arg1:(double)loop;
- (double)__EXT_NATIVE__ffmpeg_player_get_loop:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_set_volume:(double)player arg1:(double)volume;
- (double)__EXT_NATIVE__ffmpeg_player_get_volume:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_get_info:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_player_get_stats:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_player_update:(double)player;
- (double)__EXT_NATIVE__ffmpeg_player_get_frame_info:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_player_read_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_player_read_frame_rgba:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_probe:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_thumbnail:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_image_free:(double)image;
- (double)__EXT_NATIVE__ffmpeg_audio_clip_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_audio_clip_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_audio_clip_free:(double)clip;
- (double)__EXT_NATIVE__ffmpeg_recorder_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_recorder_finish:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_cancel:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_is_open:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_set_paused:(double)recorder arg1:(double)paused;
- (double)__EXT_NATIVE__ffmpeg_recorder_is_frame_due:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_get_pixel_format:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_get_width:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_get_height:(double)recorder;
- (double)__EXT_NATIVE__ffmpeg_recorder_add_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_recorder_add_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_recorder_mix_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__ffmpeg_recorder_get_stats:(double)recorder arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMFFmpeg_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMFFmpeg_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

