var _gw = display_get_gui_width(), _gh = display_get_gui_height();
if (ff_demo_button(_gw - 124, 8, 112, 36, "Back") || keyboard_check_released(vk_escape)) { room_goto(rm_ffmpeg_menu); exit; }
var _x = _gw - 420, _y = 8;
draw_set_alpha(0.6); draw_set_colour(c_black); draw_rectangle(0, _gh - 34, _gw, _gh, false); draw_set_alpha(1);
ff_demo_text(16, _gh - 26, message);

if (recorder < 0)
{
    for (var _i = 0; _i < 3; _i++) if (ff_demo_button(_gw / 2 - 250 + _i * 88, 8, 80, 44, kinds[_i].name, kind == _i, !saving)) kind = _i;
    if (ff_demo_button(_gw / 2 + 30, 8, 150, 44, saving ? "saving..." : "Record", true, !saving, FF_COL_RED)) start();
    if (last_file != "" && !saving)
    {
        if (surface_exists(last_picture)) draw_surface(last_picture, _gw - 256, 60);
        if (ff_demo_button(_gw - 256, 202, 240, 44, "Play the recording", true)) { global.ff_open = last_file; room_goto(rm_ffmpeg_player); }
    }
}
else
{
    var _st = ffmpeg_recorder_get_stats(recorder);
    if (_st != undefined)
    {
        if (current_time mod 1000 < 600 && !paused) { draw_set_colour(FF_COL_RED); draw_circle(_gw / 2 - 228, 30, 10, false); }
        ff_demo_text(_gw / 2 - 206, 30, ff_demo_time(_st.time) + "   " + ff_demo_size(_st.bytes) + "   dropped " + string(_st.frames_dropped) + "   " + string_format(_st.encode_ms, 0, 1) + " ms", c_white, 1, fa_left, fa_middle);
    }
    if (ff_demo_button(_gw / 2 + 110, 8, 90, 44, paused ? "Go on" : "Pause", paused)) { paused = !paused; ffmpeg_recorder_set_paused(recorder, paused); }
    if (ff_demo_button(_gw / 2 + 208, 8, 90, 44, "Stop", true, true, FF_COL_RED))
    {
        ffmpeg_recorder_finish(recorder);
        recorder = -1;
        saving = true;
        tune_next = 0;
    }
}
