var _gw = display_get_gui_width(), _gh = display_get_gui_height();
draw_clear(FF_COL_BG);
if (ff_demo_header("Tests") && !GMFFMPEG_AUTOTEST) { room_goto(rm_ffmpeg_menu); exit; }
ff_demo_text(20, 64, (done ? "done: " : "running: ") + string(passed) + " passed, " + string(failed) + " failed, " + string(skipped) + " skipped", failed > 0 ? FF_COL_RED : FF_COL_GOOD, 1.1);
var _n = array_length(lines), _rows = floor((_gh - 110) / 20), _first = max(0, _n - _rows);
for (var _i = _first; _i < _n; _i++)
{
    var _s = lines[_i];
    ff_demo_text(20, 96 + (_i - _first) * 20, _s, string_pos("FAIL", _s) == 1 ? FF_COL_RED : (string_pos("PASS", _s) == 1 ? FF_COL_DIM : FF_COL_TEXT), 0.85);
}
