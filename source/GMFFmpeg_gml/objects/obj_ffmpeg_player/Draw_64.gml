var _gw = display_get_gui_width(), _gh = display_get_gui_height();
draw_clear(FF_COL_BG);
if (ff_demo_header("Video player")) { room_goto(rm_ffmpeg_menu); exit; }

// The files
var _side = 250, _y = 66;
for (var _i = 0; _i < array_length(files); _i++)
{
    if (ff_demo_button(12, _y, _side - 24, 34, string_replace(files[_i], "ffmpeg_", ""), files[_i] == file)) open_file(files[_i]);
    _y += 40;
}
if (os_type == os_windows || os_type == os_macosx || os_type == os_linux)
{
    if (ff_demo_button(12, _y + 6, _side - 24, 34, "Open a file..."))
    {
        var _name = get_open_filename("Video and sound|*.mp4;*.mov;*.m4v;*.mkv;*.webm;*.avi;*.gif;*.mp3;*.m4a;*.ogg;*.opus;*.flac;*.wav|All files|*.*", "");
        if (_name != "") open_file(_name);
    }
}

// The picture, on a chequered board so transparency shows
var _vx = _side, _vy = 62, _vw = _gw - _side - 12, _vh = _gh - _vy - 172;
draw_set_colour(c_black);
draw_rectangle(_vx, _vy, _vx + _vw, _vy + _vh, false);
var _info = opened ? ffmpeg_player_get_info(player) : undefined;
if (_info != undefined && _info.has_alpha)
{
    var _k = min(_vw / _info.width, _vh / _info.height), _bw = _info.width * _k, _bh = _info.height * _k, _bx = _vx + (_vw - _bw) / 2, _by = _vy + (_vh - _bh) / 2;
    for (var _cx = 0; _cx < _bw; _cx += 24)
        for (var _cy = 0; _cy < _bh; _cy += 24)
        {
            draw_set_colour(((_cx + _cy) / 24) mod 2 == 0 ? make_colour_rgb(110, 110, 118) : make_colour_rgb(82, 82, 90));
            draw_rectangle(_bx + _cx, _by + _cy, _bx + min(_bw, _cx + 24) - 1, _by + min(_bh, _cy + 24) - 1, false);
        }
}
var _shown = player > 0 && ffmpeg_player_draw(player, _vx, _vy, _vw, _vh);
if (error != "") ff_demo_text(_vx + _vw / 2, _vy + _vh / 2, error, FF_COL_RED, 1.1, fa_center, fa_middle);
else if (!opened) ff_demo_text(_vx + _vw / 2, _vy + _vh / 2, "opening...", FF_COL_DIM, 1.2, fa_center, fa_middle);
else if (!_info.has_video)
{
    if (array_length(thumbs) == 0) ask_thumb(7, 0);   // a sound file: its cover, if it has one
    else if (surface_exists(thumbs[7])) draw_surface(thumbs[7], _vx + (_vw - surface_get_width(thumbs[7])) / 2, _vy + _vh / 2 - 100);
    ff_demo_text(_vx + _vw / 2, _vy + _vh / 2 + 20, "sound only", FF_COL_DIM, 1.4, fa_center, fa_middle);
}

if (facts && _info != undefined)
{
    var _st = ffmpeg_player_get_stats(player);
    var _t = _info.format + ", " + ff_demo_time(_info.duration) + ", " + string(_info.bit_rate div 1000) + " kbit/s\n";
    if (_info.has_video) _t += _info.video_codec + " " + _info.video_profile + ", " + string(_info.width) + " x " + string(_info.height) + ", " + string_format(_info.frame_rate, 0, 2)
        + " fps, " + _info.pixel_format + (_info.rotation != 0 ? ", turned " + string(_info.rotation) : "") + "\n";
    for (var _i = 0; _i < array_length(_info.audio_tracks); _i++)
    {
        var _a = _info.audio_tracks[_i];
        _t += "sound: " + _a.codec + ", " + string(_a.sample_rate) + " Hz, " + string(_a.channels) + " ch " + _a.language + "\n";
    }
    for (var _i = 0; _i < min(4, array_length(_info.tags)); _i++) _t += _info.tags[_i].key + ": " + _info.tags[_i].text + "\n";
    _t += "\ndecoder: " + _st.video_decoder + " / " + _st.audio_decoder + (_st.hardware != "" ? "  (GPU: " + _st.hardware + ")" : "  (CPU)") + "\n"
        + "pictures: " + string(_st.frames_shown) + " shown, " + string(_st.frames_dropped) + " dropped, " + string(_st.frames_queued) + " ready\n"
        + "decode: " + string_format(_st.decode_ms, 0, 2) + " ms    sound ready: " + string_format(_st.audio_queued, 0, 2) + " s    gaps: " + string(_st.audio_underruns) + "\n"
        + "picture against sound: " + string_format(_st.sync_offset * 1000, 0, 1) + " ms";
    draw_set_alpha(0.75); draw_set_colour(c_black); draw_rectangle(_vx + 10, _vy + 10, _vx + 560, _vy + 24 + string_height(_t), false); draw_set_alpha(1);
    ff_demo_text(_vx + 20, _vy + 16, _t);
}

// The bar
var _state = player > 0 ? ffmpeg_player_get_state(player) : FFmpegPlayerState.Closed, _dur = player > 0 ? ffmpeg_player_get_duration(player) : 0;
var _pos = player > 0 ? ffmpeg_player_get_position(player) : 0;
var _bx = _vx + 60, _bw = _vw - 120, _by = _gh - 92;
for (var _i = 0; _i < array_length(thumbs); _i++)
{
    if (!surface_exists(thumbs[_i]) || (_info != undefined && !_info.has_video)) continue;
    var _tw = _bw / 8 - 4, _th = 46, _sw = surface_get_width(thumbs[_i]), _sh = surface_get_height(thumbs[_i]), _k = min(_tw / _sw, _th / _sh);
    draw_surface_ext(thumbs[_i], _bx + _bw / 8 * (_i + 0.5) - _sw * _k / 2, _by - 60, _k, _k, 0, c_white, 1);
}
draw_set_colour(FF_COL_ROW);
draw_roundrect_ext(_bx, _by, _bx + _bw, _by + 10, 10, 10, false);
if (_dur > 0)
{
    draw_set_colour(FF_COL_ON);
    draw_roundrect_ext(_bx, _by, _bx + max(6, _bw * _pos / _dur), _by + 10, 10, 10, false);
    draw_circle(_bx + _bw * _pos / _dur, _by + 5, 9, false);
    if (opened && device_mouse_check_button_pressed(0, mb_left) && ff_demo_in(_bx - 10, _by - 12, _bw + 20, 34))
    {
        drag = true;
        resume = _state == FFmpegPlayerState.Playing;
        ffmpeg_player_pause(player);
        drag_x = -1;
    }
    if (drag)
    {
        var _t = clamp((ff_demo_mx() - _bx) / _bw, 0, 1) * _dur, _up = !device_mouse_check_button(0, mb_left);
        if (ff_demo_mx() != drag_x || _up) ffmpeg_player_seek(player, _t, true);
        drag_x = ff_demo_mx();
        if (_up) { drag = false; if (resume) ffmpeg_player_play(player); }
    }
}
ff_demo_text(_bx - 10, _by + 5, ff_demo_time(_pos), FF_COL_TEXT, 1, fa_right, fa_middle);
ff_demo_text(_bx + _bw + 10, _by + 5, ff_demo_time(_dur), FF_COL_TEXT, 1, fa_left, fa_middle);

// Buttons
_y = _gh - 62;
var _x = _vx, _playing = _state == FFmpegPlayerState.Playing || _state == FFmpegPlayerState.Buffering;
if (ff_demo_button(_x, _y, 100, 48, _playing ? "Pause" : "Play", !_playing, opened) || (opened && keyboard_check_pressed(vk_space)))
{
    if (_playing) ffmpeg_player_pause(player);
    else ffmpeg_player_play(player);
}
_x += 108;
if (ff_demo_button(_x, _y, 60, 48, "-5 s", false, opened) || keyboard_check_pressed(vk_left)) ffmpeg_player_seek(player, _pos - 5, true);
_x += 66;
if (ff_demo_button(_x, _y, 60, 48, "+5 s", false, opened) || keyboard_check_pressed(vk_right)) ffmpeg_player_seek(player, _pos + 5, true);
_x += 66;
if (ff_demo_button(_x, _y, 70, 48, "Step", false, opened && !_playing)) ffmpeg_player_step(player);
_x += 84;
if (ff_demo_button(_x, _y, 70, 48, "Loop", loop, opened)) { loop = !loop; ffmpeg_player_set_loop(player, loop); }
_x += 84;
var _rates = [0.5, 1, 1.5, 2];
for (var _i = 0; _i < 4; _i++)
{
    if (ff_demo_button(_x, _y, 52, 48, "x" + string(_rates[_i]), rate == _rates[_i], opened)) { rate = _rates[_i]; ffmpeg_player_set_playback_rate(player, rate); }
    _x += 56;
}
_x += 12;
if (ff_demo_button(_x, _y, 44, 48, "-", false, opened)) { volume = max(0, volume - 0.1); ffmpeg_player_set_volume(player, volume); }
ff_demo_text(_x + 92, _y + 24, "volume " + string(round(volume * 100)), FF_COL_TEXT, 1, fa_center, fa_middle);
if (ff_demo_button(_x + 140, _y, 44, 48, "+", false, opened)) { volume = min(2, volume + 0.1); ffmpeg_player_set_volume(player, volume); }
if (ff_demo_button(_gw - 92, _y, 80, 48, "Facts", facts, opened)) facts = !facts;
