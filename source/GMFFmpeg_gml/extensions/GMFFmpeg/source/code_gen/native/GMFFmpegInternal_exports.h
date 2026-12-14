// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMFFmpeg_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMFFmpeg_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE__ffmpeg_is_supported();
GMEXPORT char* __EXT_NATIVE__ffmpeg_get_version();
GMEXPORT char* __EXT_NATIVE__ffmpeg_get_license();
GMEXPORT char* __EXT_NATIVE__ffmpeg_get_configuration();
GMEXPORT char* __EXT_NATIVE__ffmpeg_last_error();
GMEXPORT double __EXT_NATIVE__ffmpeg_set_log_level(double level);
GMEXPORT double __EXT_NATIVE__ffmpeg_set_folders(char* save_folder, char* included_folder);
GMEXPORT double __EXT_NATIVE__ffmpeg_shutdown();
GMEXPORT double __EXT_NATIVE__ffmpeg_get_open_count();
GMEXPORT char* __EXT_NATIVE__ffmpeg_find_video_encoder(double codec, double hardware);
GMEXPORT char* __EXT_NATIVE__ffmpeg_memory_file_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_memory_file_free(char* path);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_open(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_close(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_play(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_pause(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_state(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_seek(double player, double seconds, double accurate);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_step(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_position(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_duration(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_playback_rate(double player, double rate);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_playback_rate(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_loop(double player, double loop);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_loop(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_set_volume(double player, double volume);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_volume(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_info(double player, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_stats(double player, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_update(double player);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_get_frame_info(double player, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_read_frame(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_player_read_frame_rgba(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_probe(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_thumbnail(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_image_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_image_free(double image);
GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_audio_clip_free(double clip);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_finish(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_cancel(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_is_open(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_set_paused(double recorder, double paused);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_is_frame_due(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_pixel_format(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_width(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_height(double recorder);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_add_frame(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_add_audio(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_mix_audio(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__ffmpeg_recorder_get_stats(double recorder, char* __ret_buffer, double __ret_buffer_length);

