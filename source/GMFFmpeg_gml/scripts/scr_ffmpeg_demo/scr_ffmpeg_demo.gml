// GMFFmpeg demo: a small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro FF_COL_BG       make_colour_rgb(18, 20, 28)
#macro FF_COL_PANEL    make_colour_rgb(32, 36, 48)
#macro FF_COL_ROW      make_colour_rgb(42, 47, 62)
#macro FF_COL_BTN      make_colour_rgb(58, 66, 90)
#macro FF_COL_BTN_HOT  make_colour_rgb(84, 96, 130)
#macro FF_COL_ON       make_colour_rgb(64, 132, 214)
#macro FF_COL_RED      make_colour_rgb(214, 62, 62)
#macro FF_COL_GOOD     make_colour_rgb(96, 200, 120)
#macro FF_COL_TEXT     make_colour_rgb(232, 236, 244)
#macro FF_COL_DIM      make_colour_rgb(150, 160, 180)

// The Autotest configuration (Igor --config=Autotest) runs the checks at start-up
#macro GMFFMPEG_AUTOTEST false
#macro Autotest:GMFFMPEG_AUTOTEST true

/// Sizes the GUI layer to the window so the short side is at most 720 units. Call once per step.
function ff_demo_fit_gui()
{
    var _w = window_get_width(), _h = window_get_height();
    if (_w <= 0 || _h <= 0) return;
    var _k = max(0.25, min(_w, _h) / 720), _gw = round(_w / _k), _gh = round(_h / _k);
    if (display_get_gui_width() != _gw || display_get_gui_height() != _gh) display_set_gui_size(_gw, _gh);
}

function ff_demo_mx() { return device_mouse_x_to_gui(0); }
function ff_demo_my() { return device_mouse_y_to_gui(0); }
function ff_demo_in(_x, _y, _w, _h) { return point_in_rectangle(ff_demo_mx(), ff_demo_my(), _x, _y, _x + _w, _y + _h); }

function ff_demo_text(_x, _y, _text, _colour = FF_COL_TEXT, _scale = 1, _halign = fa_left, _valign = fa_top)
{
    draw_set_halign(_halign); draw_set_valign(_valign);
    draw_text_transformed_colour(_x, _y, _text, _scale, _scale, 0, _colour, _colour, _colour, _colour, 1);
    draw_set_halign(fa_left); draw_set_valign(fa_top);
}

/// A button; true on the frame it is released over it
function ff_demo_button(_x, _y, _w, _h, _label, _on = false, _enabled = true, _colour = FF_COL_ON)
{
    var _hot = _enabled && ff_demo_in(_x, _y, _w, _h);
    draw_set_alpha(_enabled ? 1 : 0.4);
    draw_set_colour(_on ? _colour : (_hot ? FF_COL_BTN_HOT : FF_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 12, 12, false);
    draw_set_alpha(1);
    ff_demo_text(_x + _w / 2, _y + _h / 2, _label, _enabled ? FF_COL_TEXT : FF_COL_DIM, 1, fa_center, fa_middle);
    return _hot && device_mouse_check_button_released(0, mb_left);
}

/// The top bar. True when Back is used
function ff_demo_header(_title)
{
    var _gw = display_get_gui_width();
    draw_set_colour(FF_COL_PANEL);
    draw_rectangle(0, 0, _gw, 52, false);
    ff_demo_text(20, 26, _title, FF_COL_TEXT, 1.4, fa_left, fa_middle);
    return ff_demo_button(_gw - 124, 8, 112, 36, "Back") || keyboard_check_released(vk_escape);
}

/// "1:05"
function ff_demo_time(_seconds)
{
    var _s = floor(max(0, _seconds)), _r = _s mod 60;
    return string(_s div 60) + ":" + (_r < 10 ? "0" : "") + string(_r);
}

function ff_demo_size(_bytes) { return _bytes >= 1048576 ? string_format(_bytes / 1048576, 0, 1) + " MB" : string(ceil(_bytes / 1024)) + " KB"; }

function ff_demo_platform()
{
    if (os_browser != browser_not_a_browser) return "HTML5";
    switch (os_type)
    {
        case os_android: return "Android";
        case os_ios: return "iOS";
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
    }
    return "other";
}

/// A sound made of samples, as ffmpeg_sound_load gives them: _wave(seconds) returns -1 .. 1
function ff_demo_make_sound(_seconds, _wave)
{
    var _rate = 24000, _n = floor(_seconds * _rate), _buffer = buffer_create(_n * 2, buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++) buffer_write(_buffer, buffer_s16, clamp(_wave(_i / _rate), -1, 1) * 32000);
    return { sound: audio_create_buffer_sound(_buffer, buffer_s16, _rate, 0, _n * 2, audio_mono), buffer: _buffer, bytes: _n * 2, sample_rate: _rate, channels: 1, duration: _seconds };
}

/// Player options for the autotest: on phones every player opens at volume 0 (global.ffmpeg_test_silent)
function ffmpeg_test_options()
{
    var _o = new FFmpegPlayerOptions();
    if (variable_global_exists("ffmpeg_test_silent") && global.ffmpeg_test_silent) _o.volume = 0;
    return _o;
}
