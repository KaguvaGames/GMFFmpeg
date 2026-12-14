var _gw = display_get_gui_width(), _gh = display_get_gui_height();
draw_clear(FF_COL_BG);
if (backdrop > 0) ffmpeg_player_draw(backdrop, 0, 0, _gw, _gh, FFmpegFit.Cover);
draw_set_alpha(0.55); draw_set_colour(c_black); draw_rectangle(0, 0, _gw, _gh, false); draw_set_alpha(1);

ff_demo_text(_gw / 2, _gh * 0.16, "GMFFmpeg", c_white, 4, fa_center, fa_middle);
ff_demo_text(_gw / 2, _gh * 0.16 + 52, "video and audio files for GameMaker", FF_COL_TEXT, 1.3, fa_center, fa_middle);
var _ok = ffmpeg_is_supported(), _w = 420, _x = (_gw - _w) / 2, _y = _gh * 0.36;
if (ff_demo_button(_x, _y, _w, 74, "Video player", false, _ok)) { global.ff_open = ""; room_goto(rm_ffmpeg_player); }
if (ff_demo_button(_x, _y + 90, _w, 74, "Record gameplay", false, _ok)) room_goto(rm_ffmpeg_record);
if (ff_demo_button(_x, _y + 180, _w, 74, "Run the tests")) room_goto(rm_ffmpeg_tests);
ff_demo_text(_gw / 2, _gh - 64, _ok ? ffmpeg_get_version() : global.ff_message, FF_COL_TEXT, 1, fa_center);
if (_ok) ff_demo_text(_gw / 2, _gh - 40, "FFmpeg is free software under the " + ffmpeg_get_license(), FF_COL_DIM, 1, fa_center);
