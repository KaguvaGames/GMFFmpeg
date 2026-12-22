/// Autotest. The clips (tools/make_clips.py) show four colours and, below, the picture's number as 8 black or white
/// cells, with a 440 Hz tone: every check compares what arrives with what was drawn. Recordings are made the same way
/// and read back. Results: the screen, the debug output and gmffmpeg_autotest_log.txt in the save folder.
#macro FF_LOG_FILE "gmffmpeg_autotest_log.txt"
passed = 0; failed = 0; skipped = 0;
// On phones the test is silent: they are shared and in people's homes. Everything still plays, at volume 0
global.ffmpeg_test_silent = os_type == os_android || os_type == os_ios;   // called from methods bound to structs, so not an instance variable
if (global.ffmpeg_test_silent) audio_master_gain(0);
lines = [];
done = false;
index = 0;
st = undefined;
test_began = 0;
begun = current_time;
pattern_colours = [[200, 30, 30], [30, 200, 30], [30, 30, 200], [200, 200, 40]];
tmp = buffer_create(320 * 240 * 4, buffer_fixed, 1);
pattern_surface = -1;
if (file_exists(FF_LOG_FILE)) file_delete(FF_LOG_FILE);

log = function(_s)
{
    array_push(lines, _s);
    show_debug_message("GMFFmpeg: " + _s);
    var _f = file_text_open_append(FF_LOG_FILE);
    file_text_write_string(_f, _s);
    file_text_writeln(_f);
    file_text_close(_f);
};
check = function(_ok, _what, _detail = "")
{
    if (_ok) passed++;
    else failed++;
    log((_ok ? "PASS " : "FAIL ") + _what + (is_string(_detail) && _detail == "" ? "" : "  [" + string(_detail) + "]"));
    return _ok;
};
skip = function(_what) { skipped++; log("SKIP " + _what); };
near = function(_a, _b, _tolerance) { return abs(_a - _b) <= _tolerance; };

/// The colours and the number of a picture in a surface. _turned: the clip shown turned by 90 degrees clockwise
read_surface = function(_surface, _turned = false)
{
    var _r = { worst: 0, number: 0, unsure: 0, alpha_top: 255, alpha_mid: 255, alpha_low: 255 };
    if (!surface_exists(_surface)) { _r.worst = 999; _r.number = -1; return _r; }
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _b = buffer_create(_w * _h * 4, buffer_fixed, 1);
    buffer_get_surface(_b, _surface, 0);
    var _at = method({ b: _b, w: _w, kx: _w / (_turned ? 240 : 320), ky: _h / (_turned ? 320 : 240), turned: _turned, swap: __ffmpeg_tools().swap_get }, function(_x, _y)
    {
        var _px = floor((turned ? 239 - _y : _x) * kx), _py = floor((turned ? _x : _y) * ky), _c = buffer_peek(b, (_py * w + _px) * 4, buffer_u32);
        var _o = [_c & 255, (_c >> 8) & 255, (_c >> 16) & 255, (_c >> 24) & 255];
        return swap ? [_o[2], _o[1], _o[0], _o[3]] : _o;
    });
    for (var _c = 0; _c < 4; _c++)
        for (var _y = 120; _y <= 150; _y += 30)
        {
            var _p = _at(_c * 80 + 40, _y);
            for (var _k = 0; _k < 3; _k++) _r.worst = max(_r.worst, abs(_p[_k] - pattern_colours[_c][_k]));
        }
    for (var _i = 0; _i < 8; _i++)
    {
        var _v = _at(_i * 40 + 20, 210)[1];
        if (_v > 127) _r.number |= 1 << _i;
        _r.unsure = max(_r.unsure, min(abs(_v - 16), abs(_v - 235)));
    }
    _r.alpha_top = _at(160, 40)[3]; _r.alpha_mid = _at(160, 130)[3]; _r.alpha_low = _at(20, 210)[3];
    buffer_delete(_b);
    return _r;
};

/// The same pattern, drawn by the game
draw_pattern = function(_w, _h, _number, _alpha = false)
{
    if (surface_exists(pattern_surface) && surface_get_width(pattern_surface) != _w) surface_free(pattern_surface);
    if (!surface_exists(pattern_surface)) pattern_surface = surface_create(_w, _h);
    surface_set_target(pattern_surface);
    draw_clear_alpha(c_black, 1);
    gpu_set_blendenable(false);
    for (var _c = 0; _c < 4; _c++)
    {
        var _p = pattern_colours[_c];
        draw_set_colour(make_colour_rgb(_p[0], _p[1], _p[2]));
        if (_alpha) draw_set_alpha(0);
        draw_rectangle(_w * _c / 4, 0, _w * (_c + 1) / 4 - 1, _h * 3 / 8 - 1, false);
        if (_alpha) draw_set_alpha(0.5);
        draw_rectangle(_w * _c / 4, _h * 3 / 8, _w * (_c + 1) / 4 - 1, _h * 3 / 4 - 1, false);
        draw_set_alpha(1);
    }
    for (var _b = 0; _b < 8; _b++)
    {
        draw_set_colour((_number >> _b) & 1 ? make_colour_rgb(235, 235, 235) : make_colour_rgb(16, 16, 16));
        draw_rectangle(_w * _b / 8, _h * 3 / 4, _w * (_b + 1) / 8 - 1, _h, false);
    }
    gpu_set_blendenable(true);
    draw_set_colour(c_white);
    surface_reset_target();
    return pattern_surface;
};

/// Frequency and loudness of part of a sound from ffmpeg_sound_load
measure = function(_sound, _from, _seconds)
{
    var _n = floor(_seconds * _sound.sample_rate), _at = floor(_from * _sound.sample_rate), _ch = _sound.channels, _last = 0, _cross = 0, _peak = 0, _size = _sound.bytes div 2;
    for (var _i = 0; _i < _n; _i++)
    {
        var _k = (_at + _i) * _ch;
        if (_k >= _size) break;
        var _v = buffer_peek(_sound.buffer, _k * 2, buffer_s16);
        if (_last < 0 && _v > 0) _cross++;
        if (_v != 0) _last = _v;
        _peak = max(_peak, abs(_v));
    }
    return { hz: _cross / _seconds, peak: _peak / 32768 };
};

/// First moment louder than _level, in seconds
onset = function(_sound, _level)
{
    for (var _i = 0; _i < _sound.bytes div 2; _i += _sound.channels)
        if (abs(buffer_peek(_sound.buffer, _i * 2, buffer_s16)) > _level * 32768) return _i / _sound.channels / _sound.sample_rate;
    return -1;
};

/// A check that takes time: _run(state) is called every step until it returns true
tests = [];
add = function(_name, _seconds, _run) { array_push(tests, { name: _name, seconds: _seconds, run: _run }); };

// ---------------------------------------------------------------------------------------------------------------- basics
add("basics", 5, function(_s)
{
    check(ffmpeg_is_supported(), "ffmpeg_is_supported");
    log("     " + ffmpeg_get_version() + " on " + ff_demo_platform() + ", GameMaker " + GM_runtime_version);
    check(string_pos("FFmpeg 8", ffmpeg_get_version()) > 0, "version names FFmpeg");
    check(string_pos("LGPL", ffmpeg_get_license()) == 1, "FFmpeg says it is LGPL", ffmpeg_get_license());
    var _c = ffmpeg_get_configuration();
    check(string_length(_c) > 50 && string_pos("--enable-gpl", _c) == 0 && string_pos("--enable-nonfree", _c) == 0 && string_pos("--enable-version3", _c) == 0, "no GPL, nonfree or version 3 parts in the build");
    check(ffmpeg_get_open_count() == 0, "nothing open at the start");
    return true;
});
add("wrong arguments", 5, function(_s)
{
    var _none = function(_e) { };
    check(ffmpeg_player_play(999) == FFmpegError.InvalidHandle, "play on no player");
    check(ffmpeg_last_error() != "", "ffmpeg_last_error explains it", ffmpeg_last_error());
    check(ffmpeg_player_close(0) == FFmpegError.InvalidHandle, "close on no player");
    check(ffmpeg_player_update(-5) == FFmpegError.InvalidHandle, "update on no player");
    check(ffmpeg_player_get_state(999) == FFmpegPlayerState.Closed, "state of no player");
    check(ffmpeg_player_get_info(999) == undefined, "info of no player");
    check(ffmpeg_player_get_surface(999) == -1, "surface of no player");
    check(!ffmpeg_player_draw(999, 0, 0), "draw of no player");
    check(ffmpeg_player_open("no_such_file.mp4", ffmpeg_test_options(), _none) == FFmpegError.NotFound, "opening a file that is not there", ffmpeg_last_error());
    check(ffmpeg_recorder_start("x.mp4", -4, 100, undefined, _none) < 0, "recorder with a negative size", ffmpeg_last_error());
    check(ffmpeg_recorder_start("x.unknown", 64, 64, undefined, _none) < 0, "recorder with an unknown file type", ffmpeg_last_error());
    check(ffmpeg_recorder_finish(999) == FFmpegError.InvalidHandle, "finish on no recorder");
    check(!ffmpeg_recorder_is_frame_due(999), "no frame due on no recorder");
    check(ffmpeg_image_free(999) == FFmpegError.InvalidHandle, "image_free on no image");
    check(ffmpeg_audio_clip_free(999) == FFmpegError.InvalidHandle, "audio_clip_free on no clip");
    check(ffmpeg_memory_file_create(tmp, 0, 999999999, "x") == "", "memory file beyond its buffer");
    check(ffmpeg_memory_file_free("memory:77/x") < 0, "free of no memory file");
    check(ffmpeg_get_open_count() == 0, "failures leave nothing open");
    return true;
});

// ----------------------------------------------------------------------------------------------------------------- probe
probe_file = function(_s, _file, _verify)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        check(ffmpeg_probe(ffmpeg_included_file(_file), method(_s, function(_r) { result = _r; })) == 0, "probe " + _file);
    }
    if (_s.result == undefined) return false;
    _verify(_s.result, _s.result.info);
    return true;
};
add("probe h264", 10, function(_s) { return probe_file(_s, "ffmpeg_test_h264.mp4", function(_r, _i)
{
    if (!check(_r.success && _i != undefined, "probe succeeds", _r.message)) return;
    check(_i.width == 320 && _i.height == 240, "size", string(_i.width) + "x" + string(_i.height));
    check(near(_i.duration, 4, 0.06), "duration", _i.duration);
    check(near(_i.frame_rate, 30, 0.01), "frame rate", _i.frame_rate);
    check(_i.video_codec == "h264" && _i.pixel_format == "yuv420p" && _i.bit_depth == 8, "codec", _i.video_codec + " " + _i.video_profile + " " + _i.pixel_format);
    check(_i.seekable && _i.has_video && _i.has_audio && !_i.has_alpha && !_i.is_hdr && _i.rotation == 0, "flags");
    check(array_length(_i.audio_tracks) == 1 && _i.audio_tracks[0].codec == "aac" && _i.audio_tracks[0].sample_rate == 48000 && _i.audio_tracks[0].channels == 2
        && _i.audio_tracks[0].language == "eng", "sound track", _i.audio_tracks);
    var _t = "";
    for (var _k = 0; _k < array_length(_i.tags); _k++) if (_i.tags[_k].key == "title") _t = _i.tags[_k].text;
    check(_t == "GMFFmpeg test", "title tag", _t);
}); });
add("probe hevc", 10, function(_s) { return probe_file(_s, "ffmpeg_test_hevc.mov", function(_r, _i)
{
    if (!check(_r.success && _i != undefined, "probe succeeds", _r.message)) return;
    check(_i.video_codec == "hevc" && _i.rotation == 90 && _i.width == 240 && _i.height == 320 && _i.coded_width == 320, "turned picture", string(_i.rotation) + " " + string(_i.width) + "x" + string(_i.height));
}); });
add("probe vp9", 10, function(_s) { return probe_file(_s, "ffmpeg_test_vp9_alpha.webm", function(_r, _i)
{
    if (!check(_r.success && _i != undefined, "probe succeeds", _r.message)) return;
    check(_i.video_codec == "vp9" && _i.has_alpha, "transparency is found", _i.pixel_format);
}); });
add("probe mp3", 10, function(_s) { return probe_file(_s, "ffmpeg_test_cover.mp3", function(_r, _i)
{
    if (!check(_r.success && _i != undefined, "probe succeeds", _r.message)) return;
    check(!_i.has_video && _i.has_audio && near(_i.duration, 4, 0.1), "a cover is not a video", _i.duration);
}); });
add("probe something else", 10, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        var _b = buffer_create(64, buffer_fixed, 1);
        buffer_fill(_b, 0, buffer_u8, 65, 64);
        _s.path = ffmpeg_memory_file_create(_b, 0, 64, "x.mp4");
        buffer_delete(_b);
        ffmpeg_probe(_s.path, method(_s, function(_r) { result = _r; }));
    }
    if (_s.result == undefined) return false;
    check(!_s.result.success && _s.result.error < 0 && _s.result.message != "", "not a media file", _s.result.message);
    check(ffmpeg_memory_file_free(_s.path) == 0, "memory file freed");
    return true;
});

// ---------------------------------------------------------------------------------------------------------------- player
/// Opens a clip paused, searches to exact pictures and compares the surface and the picture converted on the CPU
add_seek_test = function(_file, _turned, _alpha, _hardware, _label)
{
    add("pictures of " + _label, 25, method({ page: id, file: _file, turned: _turned, alpha: _alpha, hw: _hardware, label: _label }, function(_s)
    {
        if (_s.step == 0)
        {
            _s.step = 1;
            _s.events = [];
            _s.numbers = [60, 7, 119, 0, 31];
            _s.k = -1;
            var _o = ffmpeg_test_options();
            _o.autoplay = false;
            _o.hardware = hw;
            _s.player = ffmpeg_player_open(ffmpeg_included_file(file), _o, method(_s, function(_e) { array_push(events, _e); }));
            page.check(_s.player > 0, label + " opens", ffmpeg_last_error());
            page.check(ffmpeg_player_get_state(_s.player) != FFmpegPlayerState.Playing, "does not play yet");
            return false;
        }
        while (array_length(_s.events) > 0)
        {
            var _e = array_shift(_s.events);
            if (_e.type == FFmpegPlayerEventType.Error) { page.check(false, label, _e.message); ffmpeg_player_close(_s.player); return true; }
            if (_e.type == FFmpegPlayerEventType.Opened)
            {
                page.check(_e.info != undefined && _e.info.has_video && ffmpeg_player_get_state(_s.player) == FFmpegPlayerState.Paused, "Opened, paused");
                _s.seeked = true;
            }
            if (_e.type == FFmpegPlayerEventType.Seeked) _s.seeked = true;
        }
        if (!_s.seeked) return false;
        if (_s.k >= 0)
        {
            var _want = _s.numbers[_s.k], _surface = ffmpeg_player_get_surface(_s.player), _r = page.read_surface(_surface, turned);
            page.check(_r.number == _want, "picture " + string(_want), _r.number);
            page.check(_r.worst <= (alpha ? 24 : 16) && _r.unsure < 24, "its colours (shader)", string(_r.worst) + ", " + string(_r.unsure));
            if (alpha) page.check(_r.alpha_top < 8 && page.near(_r.alpha_mid, 128, 8) && _r.alpha_low > 247, "its transparency", string(_r.alpha_top) + " " + string(_r.alpha_mid) + " " + string(_r.alpha_low));
            if (_s.k == 0)
            {
                var _w = turned ? 240 : 320, _h = turned ? 320 : 240;
                page.check(surface_get_width(_surface) == _w && surface_get_height(_surface) == _h, "surface size");
                page.check(ffmpeg_player_read_frame_rgba(_s.player, page.tmp, 0, _w, _h) == _w * _h * 4, "read_frame_rgba", ffmpeg_last_error());
                var _worst = 0;
                for (var _c = 0; _c < 4; _c++)
                {
                    var _x = turned ? 239 - 130 : _c * 80 + 40, _y = turned ? _c * 80 + 40 : 130, _p = buffer_peek(page.tmp, (_y * _w + _x) * 4, buffer_u32);
                    for (var _n = 0; _n < 3; _n++) _worst = max(_worst, abs(((_p >> (_n * 8)) & 255) - page.pattern_colours[_c][_n]));
                }
                page.check(_worst <= (alpha ? 24 : 16), "its colours (CPU)", _worst);
                page.check(ffmpeg_player_read_frame(_s.player, page.tmp, 320 * 240 * 4 - 10) == FFmpegError.BufferTooSmall, "read_frame beyond the buffer");
            }
        }
        _s.k++;
        if (_s.k >= array_length(_s.numbers))
        {
            var _st = ffmpeg_player_get_stats(_s.player);
            page.log("     decoder " + _st.video_decoder + (_st.hardware != "" ? " on " + _st.hardware : " on the CPU") + ", " + string_format(_st.decode_ms, 0, 2) + " ms a picture");
            if (hw == FFmpegHardware.Off) page.check(_st.hardware == "", "hardware Off uses the CPU");
            if (hw == FFmpegHardware.Only && (os_type == os_windows || os_type == os_macosx))
            {
                if (_st.hardware == "") page.skip("no GPU decoder for this clip: it fell back to the CPU");
                else page.check(true, "decoded on the GPU", _st.hardware);
            }
            page.check(ffmpeg_player_close(_s.player) == 0 && ffmpeg_player_get_state(_s.player) == FFmpegPlayerState.Closed, "closed");
            return true;
        }
        _s.seeked = false;
        ffmpeg_player_seek(_s.player, (_s.numbers[_s.k] + 0.5) / 30, true);
        return false;
    }));
};
add_seek_test("ffmpeg_test_h264.mp4", false, false, FFmpegHardware.Auto, "H.264");
add_seek_test("ffmpeg_test_h264.mp4", false, false, FFmpegHardware.Off, "H.264 on the CPU");
add_seek_test("ffmpeg_test_h264.mp4", false, false, FFmpegHardware.Only, "H.264 on the GPU");
add_seek_test("ffmpeg_test_hevc.mov", true, false, FFmpegHardware.Only, "HEVC on the GPU");
add_seek_test("ffmpeg_test_hevc.mov", true, false, FFmpegHardware.Auto, "HEVC turned by 90");
add_seek_test("ffmpeg_test_vp9_alpha.webm", false, true, FFmpegHardware.Auto, "VP9 with transparency");
add_seek_test("ffmpeg_test_av1.mkv", false, false, FFmpegHardware.Auto, "AV1");

add("step", 10, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        var _o = ffmpeg_test_options();
        _o.autoplay = false; _o.start_time = 1.01;
        _s.player = ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_h264.mp4"), _o, function(_e) { });
        _s.seen = [];
    }
    var _f = ffmpeg_player_get_surface(_s.player);
    if (!surface_exists(_f)) return false;
    var _n = read_surface(_f).number;
    if (array_length(_s.seen) > 0 && _s.seen[array_length(_s.seen) - 1] == _n) return false;
    array_push(_s.seen, _n);
    if (array_length(_s.seen) < 5) { ffmpeg_player_step(_s.player); return false; }
    check(_s.seen[0] == 30 && _s.seen[2] == 32 && _s.seen[4] == 34, "start_time, then one picture per step", _s.seen);
    ffmpeg_player_close(_s.player);
    return true;
});
add("playing", 20, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        _s.opened = undefined; _s.ended = 0; _s.seeks = 0; _s.worst = 0; _s.samples = 0; _s.began = -1; _s.t0 = 0;
        _s.player = ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_h264.mp4"), ffmpeg_test_options(), method(_s, function(_e)
        {
            if (_e.type == FFmpegPlayerEventType.Opened) opened = _e;
            if (_e.type == FFmpegPlayerEventType.Ended) ended++;
            if (_e.type == FFmpegPlayerEventType.Seeked) seeks++;
        }));
    }
    var _p = _s.player, _f = ffmpeg_player_get_surface(_p), _t = ffmpeg_player_get_position(_p), _now = get_timer() / 1000000;
    switch (_s.step)
    {
        case 1:
            if (!surface_exists(_f) || _t < 0.3) return false;
            _s.began = _now; _s.t0 = _t; _s.step = 2;
            return false;
        case 2:   // the picture on screen is the one the clock asks for
            _s.worst = max(_s.worst, abs(read_surface(_f).number / 30 - _t)); _s.samples++;
            if (_now - _s.began < 1.5) return false;
            check(near(_t - _s.t0, _now - _s.began, 0.12), "plays at the right speed", string(_t - _s.t0) + " s in " + string(_now - _s.began));
            check(_s.worst < 0.1, "pictures follow the clock", string(_s.worst) + " s at worst of " + string(_s.samples));
            var _st = ffmpeg_player_get_stats(_p);
            check(abs(_st.sync_offset) < 0.06, "picture against sound", _st.sync_offset);
            log("     shown " + string(_st.frames_shown) + ", dropped " + string(_st.frames_dropped) + ", sound ready " + string(_st.audio_queued) + " s, gaps " + string(_st.audio_underruns));
            check(_st.audio_decoder == "aac" && _s.opened.error == 0, "sound decoder", _st.audio_decoder + " " + _s.opened.message);
            ffmpeg_player_pause(_p);
            check(ffmpeg_player_get_state(_p) == FFmpegPlayerState.Paused, "paused");
            _s.began = _now; _s.t0 = ffmpeg_player_get_position(_p); _s.step = 3;
            return false;
        case 3:
            if (_now - _s.began < 0.5) return false;
            check(near(_t, _s.t0, 0.05), "a pause holds the position", _t - _s.t0);
            check(ffmpeg_player_set_playback_rate(_p, 2) == 0 && ffmpeg_player_get_playback_rate(_p) == 2, "rate 2");
            check(ffmpeg_player_set_playback_rate(_p, 0) == FFmpegError.InvalidArgument, "rate 0 is refused");
            check(ffmpeg_player_set_volume(_p, global.ffmpeg_test_silent ? 0 : 0.5) == 0 && near(ffmpeg_player_get_volume(_p), global.ffmpeg_test_silent ? 0 : 0.5, 0.001), "volume");
            _s.seeks = 0; _s.step = 4;
            ffmpeg_player_seek(_p, 1, true);
            ffmpeg_player_play(_p);
            return false;
        case 4:
            if (_s.seeks == 0 || _t < 1.2) return false;
            _s.began = _now; _s.t0 = _t; _s.step = 5;
            return false;
        case 5:
            if (_now - _s.began < 1) return false;
            check(near(_t - _s.t0, 2 * (_now - _s.began), 0.25), "twice as fast", string(_t - _s.t0) + " s in " + string(_now - _s.began));
            _s.step = 6;
            return false;
        case 6:
            if (_s.ended == 0) return false;
            check(ffmpeg_player_get_state(_p) == FFmpegPlayerState.Ended && near(_t, 4, 0.1), "Ended at the end", _t);
            check(read_surface(_f).number >= 118, "the last picture stays", read_surface(_f).number);
            ffmpeg_player_set_playback_rate(_p, 1);
            ffmpeg_player_play(_p);
            _s.began = _now; _s.step = 7;
            return false;
        case 7:
            if (_now - _s.began < 0.8) return false;
            check(_t > 0.2 && _t < 0.9 && ffmpeg_player_get_state(_p) == FFmpegPlayerState.Playing, "play starts again from the beginning", _t);
            check(_s.ended == 1, "Ended once", _s.ended);
            ffmpeg_player_close(_p);
            return true;
    }
    return false;
});
add("loop", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.loops = 0; _s.max_jump = 0; _s.last = -1; _s.at = 0;
        var _o = ffmpeg_test_options();
        _o.loop = true; _o.start_time = 3.2;
        _s.player = ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_h264.mp4"), _o, method(_s, function(_e) { if (_e.type == FFmpegPlayerEventType.Looped) loops++; }));
        check(ffmpeg_player_get_loop(_s.player), "get_loop");
    }
    var _f = ffmpeg_player_get_surface(_s.player);
    if (!surface_exists(_f)) return false;
    var _n = read_surface(_f).number, _now = get_timer() / 1000000;
    if (_n != _s.last)
    {
        if (_s.last >= 0) _s.max_jump = max(_s.max_jump, _now - _s.at);
        _s.last = _n; _s.at = _now;
    }
    if (_s.loops == 0 || ffmpeg_player_get_position(_s.player) < 0.6) return false;
    var _st = ffmpeg_player_get_stats(_s.player);
    check(_s.loops == 1, "Looped once", _s.loops);
    check(_s.max_jump < 0.15, "no gap at the seam", string(_s.max_jump) + " s between pictures at most");
    check(_st.audio_underruns == 0, "no gap in the sound", _st.audio_underruns);
    ffmpeg_player_close(_s.player);
    return true;
});
add("many players and quick closing", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.players = [];
        _s.step = 1; _s.frames = 0; _s.late = 0;
        var _o = ffmpeg_test_options(); _o.loop = true; _o.volume = global.ffmpeg_test_silent ? 0 : 0.2;
        repeat (4) array_push(_s.players, ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_h264.mp4"), _o, function(_e) { }));
        repeat (6) ffmpeg_player_close(ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_vp9_alpha.webm"), _o, method(_s, function(_e) { late++; })));
    }
    var _ok = 0;
    _s.note = "";
    for (var _i = 0; _i < 4; _i++) _s.note += string(ffmpeg_player_get_state(_s.players[_i])) + " at " + string(ffmpeg_player_get_position(_s.players[_i])) + " s; ";
    for (var _i = 0; _i < 4; _i++) if (surface_exists(ffmpeg_player_get_surface(_s.players[_i])) && ffmpeg_player_get_position(_s.players[_i]) > 0.5) _ok++;
    repeat (3) ffmpeg_player_seek(_s.players[0], random(3.5), false);   // a slider being dragged
    if (++_s.frames < 90 || _ok < 3) return false;
    check(true, "four at once, one of them searched 3 times a frame");
    check(_s.late == 0, "closed players do not call back", _s.late);
    for (var _i = 0; _i < 4; _i++) ffmpeg_player_close(_s.players[_i]);
    check(ffmpeg_get_open_count() == 0, "all closed", ffmpeg_get_open_count());
    return true;
});
add("player from a buffer", 10, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        var _b = buffer_load("ffmpeg_test_av1.mkv"), _o = ffmpeg_test_options();
        _o.autoplay = false; _o.start_time = 2.01; _o.audio = false;
        _s.player = ffmpeg_player_open_buffer(_b, _o, function(_e) { });
        buffer_delete(_b);
        check(_s.player > 0, "ffmpeg_player_open_buffer", ffmpeg_last_error());
    }
    var _f = ffmpeg_player_get_surface(_s.player);
    if (!surface_exists(_f)) return false;
    check(read_surface(_f).number == 60, "its picture", read_surface(_f).number);
    ffmpeg_player_close(_s.player);
    return true;
});
add("sound file", 10, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1;
        _s.player = ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_cover.mp3"), ffmpeg_test_options(), method(_s, function(_e) { if (_e.type == FFmpegPlayerEventType.Opened) result = _e.info; if (_e.type == FFmpegPlayerEventType.Error) back = _e.message; }));
    }
    if (_s.back != undefined) { check(false, "sound file", _s.back); ffmpeg_player_close(_s.player); return true; }
    if (_s.result == undefined || ffmpeg_player_get_position(_s.player) < 0.5) return false;
    check(!surface_exists(ffmpeg_player_get_surface(_s.player)), "no picture");
    check(ffmpeg_player_get_state(_s.player) == FFmpegPlayerState.Playing, "plays");
    ffmpeg_player_close(_s.player);
    return true;
});
add("URL", 30, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.error = ""; _s.bad = "";
        var _url = environment_get_variable("GMFFMPEG_TEST_URL");
        if (_url == "") { skip("URL: set GMFFMPEG_TEST_URL to an address of ffmpeg_test_h264.mp4"); return true; }
        var _o = ffmpeg_test_options();
        _o.autoplay = false; _o.start_time = 2.01;
        log("     " + _url);
        _s.player = ffmpeg_player_open(_url, _o, method(_s, function(_e) { if (_e.type == FFmpegPlayerEventType.Error) error = _e.message; }));
        _s.other = ffmpeg_player_open(_url + ".not_there", ffmpeg_test_options(), method(_s, function(_e) { if (_e.type == FFmpegPlayerEventType.Error) bad = string(_e.error) + " " + _e.message; }));
    }
    if (_s.error != "") { check(false, "URL", _s.error); ffmpeg_player_close(_s.player); ffmpeg_player_close(_s.other); return true; }
    var _f = ffmpeg_player_get_surface(_s.player);
    if (!surface_exists(_f) || _s.bad == "") return false;
    check(read_surface(_f).number == 60, "its picture", read_surface(_f).number);
    check(ffmpeg_player_get_state(_s.other) == FFmpegPlayerState.Failed, "a missing address fails", _s.bad);
    ffmpeg_player_close(_s.player); ffmpeg_player_close(_s.other);
    return true;
});
/// Plays any file or address for 4 seconds and says how it went: GMFFMPEG_TEST_MORE, separated by |
var _more = environment_get_variable("GMFFMPEG_TEST_MORE");
if (_more != "")
{
    var _list = string_split(_more, "|", true);
    for (var _i = 0; _i < array_length(_list); _i++) add("plays " + _list[_i], 40, method({ page: id, path: _list[_i] }, function(_s)
    {
        if (_s.step == 0)
        {
            _s.step = 1; _s.opened = undefined; _s.slow = 0; _s.sum = 0; _s.count = 0; _s.last = 0;
            _s.player = ffmpeg_player_open(path, ffmpeg_test_options(), method(_s, function(_e) { if (_e.type == FFmpegPlayerEventType.Opened) opened = _e; if (_e.type == FFmpegPlayerEventType.Error) back = _e.message; }));
            if (_s.player < 0) _s.back = ffmpeg_last_error();
        }
        if (_s.back != undefined) { page.check(false, path, _s.back); ffmpeg_player_close(_s.player); return true; }
        var _t0 = get_timer();
        ffmpeg_player_get_surface(_s.player);
        var _ms = (get_timer() - _t0) / 1000, _st = ffmpeg_player_get_stats(_s.player);
        if (_st.frames_shown > max(2, _s.last)) { _s.slow = max(_s.slow, _ms); _s.sum += _ms; _s.count++; }   // not the first ones: they create the surfaces
        _s.last = _st.frames_shown;
        if (ffmpeg_player_get_position(_s.player) < 4) return false;
        var _i = _s.opened.info;
        page.check(_st.frames_dropped <= _st.frames_shown * 0.05, "plays smoothly", string(_i.width) + "x" + string(_i.height) + " " + string(_i.frame_rate) + " fps " + _i.video_codec + (_st.hardware == "" ? " CPU" : " " + _st.hardware)
            + ", decode " + string(_st.decode_ms) + " ms, shown " + string(_st.frames_shown) + ", dropped " + string(_st.frames_dropped) + ", gaps " + string(_st.audio_underruns) + ", upload " + string(_s.sum / max(1, _s.count)) + " ms, at most " + string(_s.slow) + ", " + string(fps) + " fps");
        ffmpeg_player_close(_s.player);
        return true;
    }));
}

// ------------------------------------------------------------------------------------------------------- pictures, sounds
add("thumbnails", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.got = []; _s.wanted = 3;
        var _cb = method(_s, function(_surface, _r) { array_push(got, { surface: _surface, r: _r }); });
        ffmpeg_thumbnail_surface(ffmpeg_included_file("ffmpeg_test_h264.mp4"), 1.517, 160, 0, _cb);
        ffmpeg_thumbnail_surface(ffmpeg_included_file("ffmpeg_test_hevc.mov"), 3.01, 0, 0, _cb);
        ffmpeg_thumbnail_surface(ffmpeg_included_file("ffmpeg_test_cover.mp3"), 0, 0, 0, _cb);
        if (ffmpeg_thumbnail_surface("not_there.mp4", 0, 0, 0, _cb) >= 0) _s.wanted = 4;
        else check(true, "missing file", ffmpeg_last_error());
    }
    if (array_length(_s.got) < _s.wanted) return false;
    for (var _i = 0; _i < array_length(_s.got); _i++)
    {
        var _g = _s.got[_i];
        if (string_pos("h264", _g.r.path) > 0)
        {
            var _v = read_surface(_g.surface);
            check(_g.r.width == 160 && _g.r.height == 120, "thumbnail size", string(_g.r.width) + "x" + string(_g.r.height));
            check(_v.number == 45 && _v.worst < 16, "thumbnail picture", string(_v.number) + ", colours " + string(_v.worst));
        }
        else if (string_pos("hevc", _g.r.path) > 0) check(read_surface(_g.surface, true).number == 90, "thumbnail of the turned clip", read_surface(_g.surface, true).number);
        else if (string_pos("cover", _g.r.path) > 0)
        {
            var _c = surface_exists(_g.surface) ? surface_getpixel(_g.surface, 10, 10) : 0;
            check(_g.r.width == 256 && near(colour_get_red(_c), 240, 3) && near(colour_get_blue(_c), 40, 3), "cover of the sound file", string(_g.r.width) + " " + _g.r.message);
        }
        else check(!_g.r.success && _g.surface == -1, "missing file", _g.r.message);
        if (surface_exists(_g.surface)) surface_free(_g.surface);
    }
    check(ffmpeg_get_open_count() == 0, "images freed", ffmpeg_get_open_count());
    return true;
});
add("sounds", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.got = [];
        var _cb = method(_s, function(_sound, _r) { array_push(got, [_sound, _r]); });
        ffmpeg_sound_load(ffmpeg_included_file("ffmpeg_test_h264.mp4"), _cb);
        ffmpeg_sound_load(ffmpeg_included_file("ffmpeg_test_vp9_alpha.webm"), _cb);
        ffmpeg_sound_load(ffmpeg_included_file("ffmpeg_test_cover.mp3"), _cb);
        ffmpeg_audio_clip_load(ffmpeg_included_file("ffmpeg_test_h264.mp4"), 22050, 1, method(_s, function(_r) { result = _r; }));
    }
    if (array_length(_s.got) < 3 || _s.result == undefined) return false;
    for (var _i = 0; _i < 3; _i++)
    {
        var _snd = _s.got[_i][0], _name = filename_name(_s.got[_i][1].path);
        if (!check(_snd != undefined, "sound of " + _name, _s.got[_i][1].message)) continue;
        var _m = measure(_snd, 1.2, 0.5);
        check(near(_m.hz, 440, 4) && near(_m.peak, 0.3, 0.05), "440 Hz", string(_m.hz) + " Hz, peak " + string(_m.peak));
        check(near(_snd.duration, 4, 0.1) && near(audio_sound_length(_snd.sound), _snd.duration, 0.05), "length", _snd.duration);
        check(audio_is_playing(ffmpeg_sound_play(_snd, -1, 0.2)), "GameMaker plays it");
        ffmpeg_sound_free(_snd);
    }
    check(_s.result.success && _s.result.sample_rate == 22050 && _s.result.channels == 1 && near(_s.result.bytes, 4 * 22050 * 2, 4500), "resampled clip", _s.result.bytes);
    ffmpeg_audio_clip_free(_s.result.clip);
    check(ffmpeg_get_open_count() == 0, "clips freed", ffmpeg_get_open_count());
    return true;
});

// --------------------------------------------------------------------------------------------------------------- encoders
add("encoders", 20, function(_s)
{
    var _names = ["Auto", "None", "H264", "HEVC", "AV1", "VP9", "VP8", "MPEG4", "MJPEG", "GIF"];
    for (var _i = 2; _i < 10; _i++)
    {
        var _any = ffmpeg_find_video_encoder(_i, FFmpegHardware.Auto), _gpu = _i < 5 ? ffmpeg_find_video_encoder(_i, FFmpegHardware.Only) : "";
        log("     " + _names[_i] + ": " + (_any == "" ? "none" : _any) + (_gpu != "" ? ", on the GPU " + _gpu : ""));
        if (_i >= 5) check(_any != "", "an encoder for " + _names[_i]);
    }
    if (os_type == os_windows || os_type == os_macosx) check(ffmpeg_find_video_encoder(FFmpegVideoCodec.H264, FFmpegHardware.Auto) != "", "an H.264 encoder");
    check(ffmpeg_find_video_encoder(77, 0) == "", "unknown codec");
    return true;
});

/// Records numbered pictures and a tone (not in real time), then reads everything back
add_record_test = function(_label, _file, _set, _w = 320, _h = 240, _count = 40)
{
    add("record " + _label, 60, method({ page: id, label: _label, file: _file, set: _set, count: _count, w: _w, h: _h }, function(_s)
    {
        var _video = w > 0;
        switch (_s.step)
        {
            case 0:
                var _o = new FFmpegRecorderOptions();
                _o.realtime = false; _o.frame_rate = 20; _o.audio = true; _o.alpha = false; _o.title = "Title äß"; _o.video_bitrate = 1500;
                set(_o);
                _s.o = _o; _s.n = 0; _s.event = undefined; _s.started = undefined; _s.began = current_time;
                _s.recorder = ffmpeg_recorder_start(file, w, h, _o, method(_s, function(_e)
                {
                    if (_e.type == FFmpegRecorderEventType.Started) started = _e;
                    else event = _e;
                }));
                if (!page.check(_s.recorder > 0, label + ": starts", ffmpeg_last_error())) return true;
                if (_o.audio)
                {
                    // the tone as one stream, as long as the pictures
                    var _rate = 44100, _frames = floor(count / _o.frame_rate * _rate), _b = buffer_create(_frames * 4, buffer_fixed, 1);
                    for (var _i = 0; _i < _frames; _i++)
                    {
                        var _v = 0.4 * sin(2 * pi * 440 * _i / _rate);
                        buffer_write(_b, buffer_s16, _v * 32767);
                        buffer_write(_b, buffer_s16, _v * 16000);
                    }
                    var _r = ffmpeg_recorder_add_audio(_s.recorder, _b, 0, _frames * 4, FFmpegSampleFormat.S16, _rate, 2);
                    page.check(_r == 0, "add_audio", string(_r) + " " + ffmpeg_last_error());
                    page.check(ffmpeg_recorder_add_audio(_s.recorder, _b, 0, _frames * 4 + 4, FFmpegSampleFormat.S16, _rate, 2) < 0, "add_audio beyond the buffer");
                    buffer_delete(_b);
                }
                _s.step = 1;
                return false;
            case 1:
                if (_s.event == undefined && _video)
                {
                    repeat (4)
                    {
                        if (_s.n >= count || !ffmpeg_recorder_is_frame_due(_s.recorder)) break;
                        var _r = ffmpeg_recorder_add_surface(_s.recorder, page.draw_pattern(w, h, _s.n, _s.o.alpha));
                        if (_r == FFmpegError.Busy) break;
                        if (_r != 0) { page.check(false, "add_surface", string(_r) + " " + ffmpeg_last_error()); ffmpeg_recorder_cancel(_s.recorder); return true; }
                        _s.n++;
                    }
                    if (_s.n < count) return false;
                }
                if (_s.event == undefined) page.check(ffmpeg_recorder_finish(_s.recorder) == 0, "finish");
                _s.step = 2;
                return false;
            case 2:
                if (_s.event == undefined) return false;
                if (!page.check(_s.event.type == FFmpegRecorderEventType.Finished && _s.started != undefined, label + ": Finished", _s.event.message)) return true;
                page.log("     " + _s.event.video_encoder + (_s.event.hardware ? " (GPU)" : "") + " + " + _s.event.audio_encoder + ", " + string(_s.event.frames) + " pictures, "
                    + ff_demo_size(_s.event.bytes) + ", " + string(current_time - _s.began) + " ms");
                page.check(!ffmpeg_recorder_is_open(_s.recorder), "the recorder is gone");
                page.check(page.near(_s.event.duration, count / _s.o.frame_rate, 0.12), "duration", _s.event.duration);
                if (_video) page.check(_s.event.frames == count, "number of pictures", _s.event.frames);
                page.check(file_exists(file), "the file is in the save folder", _s.event.path);
                _s.thumbs = []; _s.sound = undefined; _s.sound_back = !_s.o.audio;
                ffmpeg_probe(file, method(_s, function(_r) { result = _r; }));
                if (_video)
                {
                    _s.numbers = [0, 13, count - 1];
                    for (var _i = 0; _i < 3; _i++)
                        ffmpeg_thumbnail_surface(file, (_s.numbers[_i] + 0.5) / _s.o.frame_rate, 0, 0, method({ s: _s, i: _i }, function(_surface, _r) { array_push(s.thumbs, { i: i, surface: _surface, r: _r }); }));
                }
                if (_s.o.audio) ffmpeg_sound_load(file, method(_s, function(_sound, _r) { sound = _sound; sound_back = true; }));
                _s.step = 3;
                return false;
            case 3:
                if (_s.result == undefined || !_s.sound_back || (_video && array_length(_s.thumbs) < 3)) return false;
                var _i = _s.result.info;
                if (!page.check(_s.result.success && _i != undefined, "reads back", _s.result.message)) return true;
                page.check(_i.has_video == _video && _i.has_audio == _s.o.audio, "tracks", _i.format + ": " + _i.video_codec + " " + string(_i.audio_tracks));
                if (_video) page.check(_i.width == w div 2 * 2 && _i.height == h div 2 * 2, "size", string(_i.width) + "x" + string(_i.height));
                for (var _k = 0; _k < array_length(_s.thumbs); _k++)
                {
                    var _t = _s.thumbs[_k], _v = page.read_surface(_t.surface), _gif = _i.video_codec == "gif";
                    page.check(_v.number == _s.numbers[_t.i], "picture " + string(_s.numbers[_t.i]), string(_v.number) + " " + _t.r.message);
                    if (_s.o.alpha) page.check(_v.alpha_top < 8 && _v.alpha_low > 247 && (_gif || page.near(_v.alpha_mid, 128, 10)), "its transparency", string(_v.alpha_top) + " " + string(_v.alpha_mid) + " " + string(_v.alpha_low));
                    if (!_s.o.alpha || !_gif) page.check(_v.worst < 30, "its colours", _v.worst);
                    if (surface_exists(_t.surface)) surface_free(_t.surface);
                }
                if (_s.o.audio && page.check(_s.sound != undefined, "its sound reads back"))
                {
                    var _m = page.measure(_s.sound, 0.5, 0.5);
                    page.check(page.near(_m.hz, 440, 4) && page.near(_m.peak, 0.4, 0.06), "its tone", string(_m.hz) + " Hz, peak " + string(_m.peak));
                    page.check(page.near(_s.sound.duration, count / _s.o.frame_rate, 0.15), "its length", _s.sound.duration);
                    ffmpeg_sound_free(_s.sound);
                }
                return true;
        }
        return false;
    }));
};
if (os_type != os_linux && ffmpeg_is_supported())
{
    add_record_test("MP4, H.264 + AAC", "gmffmpeg_autotest_h264.mp4", function(_o) { });
    add_record_test("MP4, odd size", "gmffmpeg_autotest_odd.mp4", function(_o) { _o.audio = false; }, 403, 301);
    if (ffmpeg_find_video_encoder(FFmpegVideoCodec.HEVC, FFmpegHardware.Auto) != "") add_record_test("MP4, HEVC", "gmffmpeg_autotest_hevc.mp4", function(_o) { _o.video_codec = FFmpegVideoCodec.HEVC; });
}
add_record_test("WebM, VP9 + Opus", "gmffmpeg_autotest_vp9.webm", function(_o) { });
add_record_test("WebM, VP9 with transparency", "gmffmpeg_autotest_alpha.webm", function(_o) { _o.alpha = true; _o.audio = false; });
add_record_test("WebM, VP8", "gmffmpeg_autotest_vp8.webm", function(_o) { _o.video_codec = FFmpegVideoCodec.VP8; });
add_record_test("MKV, MPEG-4 + FLAC", "gmffmpeg_autotest_mpeg4.mkv", function(_o) { _o.video_codec = FFmpegVideoCodec.MPEG4; _o.audio_codec = FFmpegAudioCodec.FLAC; });
add_record_test("MOV, MJPEG + PCM", "gmffmpeg_autotest_mjpeg.mov", function(_o) { _o.video_codec = FFmpegVideoCodec.MJPEG; _o.audio_codec = FFmpegAudioCodec.PCM; _o.video_bitrate = 8000; });
add_record_test("GIF", "gmffmpeg_autotest_one.gif", function(_o) { _o.audio = false; });
add_record_test("GIF, a palette per picture, transparency", "gmffmpeg_autotest_local.gif", function(_o) { _o.audio = false; _o.gif_local_palettes = true; _o.alpha = true; });
add_record_test("M4A", "gmffmpeg_autotest_sound.m4a", function(_o) { }, 0, 0);
add_record_test("OGG", "gmffmpeg_autotest_sound.ogg", function(_o) { }, 0, 0);
add_record_test("WAV", "gmffmpeg_autotest_sound.wav", function(_o) { }, 0, 0);
add_record_test("FLAC", "gmffmpeg_autotest_sound.flac", function(_o) { }, 0, 0);

add("record in real time", 30, function(_s)
{
    var _now = get_timer() / 1000000;
    switch (_s.step)
    {
        case 0:
            _s.step = 1; _s.event = undefined; _s.started = false; _s.beep = false;
            var _o = new FFmpegRecorderOptions();
            _o.audio = true;
            _s.file = os_type == os_linux ? "gmffmpeg_autotest_live.webm" : "gmffmpeg_autotest_live.mp4";
            _s.recorder = ffmpeg_recorder_start(_s.file, 320, 240, _o, method(_s, function(_e) { if (_e.type == FFmpegRecorderEventType.Started) started = true; else event = _e; }));
            check(_s.recorder > 0 && !ffmpeg_recorder_is_frame_due(_s.recorder), "starts; no picture wanted before Started", ffmpeg_last_error());
            _s.sound = ff_demo_make_sound(0.3, function(_t) { return 0.6 * sin(2 * pi * 1000 * _t); });
            return false;
        case 1:
            if (_s.event != undefined) { check(false, "recording", _s.event.message); return true; }
            if (!_s.started) return false;
            // the file's clock started on the worker thread, up to a frame ago. From here on the test compares with the
            // moments things really happened at, not the planned ones: a slow machine draws few frames
            // _s.slack: how long the measured calls themselves took (a busy machine can hold the game up inside one)
            var _c = get_timer() / 1000000, _first = ffmpeg_recorder_get_stats(_s.recorder);
            _s.slack = get_timer() / 1000000 - _c;
            _s.zero = get_timer() / 1000000 - (_first == undefined ? 0 : _first.time);
            _s.began = _now; _s.step = 2; _s.lost = 0; _s.drawn = 0;
            return false;
        case 2:   // 1.2 s, a pause of 0.8 s, 1.3 s more. The beep comes 0.6 s after the pause, with a white field
            var _t = _now - _s.began;
            if (_t > 1.2 && _t < 2 && !_s.paused) { _s.paused = true; var _c = get_timer() / 1000000, _ok = ffmpeg_recorder_set_paused(_s.recorder, true) == 0; _s.pause_at = get_timer() / 1000000; _s.slack += _s.pause_at - _c; check(_ok, "pause"); }
            if (_t >= 2 && _s.paused) { _s.paused = false; var _c = get_timer() / 1000000; ffmpeg_recorder_set_paused(_s.recorder, false); _s.lost = get_timer() / 1000000 - _s.pause_at; _s.slack += get_timer() / 1000000 - _c; }
            if (_t > 2.6 && !_s.beep) { _s.beep = true; _s.beep_at = get_timer() / 1000000 - _s.zero - _s.lost; _s.beep_took = -1; ffmpeg_sound_play(_s.sound, _s.recorder, 0.5); }
            if (!_s.paused) _s.drawn++;
            ffmpeg_recorder_add_surface(_s.recorder, draw_pattern(640, 480, _s.beep ? 255 : 0));
            if (_s.beep && _s.beep_took < 0) _s.beep_took = get_timer() / 1000000 - _s.zero - _s.lost - _s.beep_at;   // from the sound to its picture
            if (_t < 3.3) return false;
            var _c = get_timer() / 1000000, _st = ffmpeg_recorder_get_stats(_s.recorder);
            _s.slack += get_timer() / 1000000 - _c;
            if (_st == undefined) { check(false, "still recording", _s.event == undefined ? "" : _s.event.message); return true; }
            _s.length = get_timer() / 1000000 - _s.zero - _s.lost;
            check(near(_st.time, _s.length, 0.03 + _s.slack), "time without the pause", string(_st.time) + ", " + string(_s.length) + " expected, calls took " + string_format(_s.slack, 0, 3));
            log("     " + string(_st.frames) + " pictures, " + string(_st.frames_dropped) + " dropped, " + string_format(_st.encode_ms, 0, 2) + " ms a picture");
            ffmpeg_recorder_finish(_s.recorder);
            _s.step = 3;
            return false;
        case 3:
            if (_s.event == undefined) return false;
            if (!check(_s.event.type == FFmpegRecorderEventType.Finished && near(_s.event.duration, _s.length, 0.1), "Finished", string(_s.event.duration) + ", " + string(_s.length) + " expected " + _s.event.message)) return true;
            check(_s.event.frames >= min(60, _s.drawn * 0.9), "about 30 pictures a second, or every frame of a slow game", string(_s.event.frames) + " of " + string(_s.drawn));
            _s.step = 4;
            ffmpeg_sound_load(_s.file, method(_s, function(_sound, _r) { back = _sound; step = _sound == undefined ? 9 : 5; }));
            return false;
        case 5:
            _s.at = onset(_s.back, 0.1);
            ffmpeg_sound_free(_s.back);
            check(near(_s.at, _s.beep_at, 0.06 + _s.beep_took), "the beep is where it was played", string(_s.at) + ", " + string(_s.beep_at) + " expected, calls took " + string_format(_s.beep_took, 0, 3));
            _s.pics = [undefined, undefined];
            ffmpeg_thumbnail_surface(_s.file, _s.at - 0.1, 0, 0, method(_s, function(_f, _r) { pics[0] = _f; }));
            ffmpeg_thumbnail_surface(_s.file, _s.at + 0.1 + _s.beep_took, 0, 0, method(_s, function(_f, _r) { pics[1] = _f; }));
            _s.step = 6;
            return false;
        case 6:
            if (_s.pics[0] == undefined || _s.pics[1] == undefined) return false;
            var _a = read_surface(_s.pics[0]).number, _b = read_surface(_s.pics[1]).number;
            check(_a == 0 && _b == 255, "sound and picture agree within 0.1 s", string(_a) + ", " + string(_b));
            if (surface_exists(_s.pics[0])) surface_free(_s.pics[0]);
            if (surface_exists(_s.pics[1])) surface_free(_s.pics[1]);
            ffmpeg_sound_free(_s.sound);
            return true;
        case 9:
            check(false, "its sound reads back");
            return true;
    }
    return false;
});
add("cancel", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.event = undefined; _s.n = 0; _s.bad = "";
        var _o = new FFmpegRecorderOptions(); _o.realtime = false;
        _s.recorder = ffmpeg_recorder_start("gmffmpeg_autotest_cancel.webm", 320, 240, _o, method(_s, function(_e) { if (_e.type != FFmpegRecorderEventType.Started) event = _e; }));
        // a name that cannot be a file: it is a folder
        directory_create("gmffmpeg_autotest_folder.webm");
        _s.other = ffmpeg_recorder_start("gmffmpeg_autotest_folder.webm", 320, 240, _o, method(_s, function(_e) { if (_e.type != FFmpegRecorderEventType.Started) bad = (_e.type == FFmpegRecorderEventType.Error ? "Error: " : "not refused ") + _e.message; }));
        if (_s.other < 0) _s.bad = "Error: " + ffmpeg_last_error();
    }
    if (_s.n < 10)
    {
        if (ffmpeg_recorder_is_frame_due(_s.recorder) && ffmpeg_recorder_add_surface(_s.recorder, draw_pattern(320, 240, _s.n)) == 0) _s.n++;
        if (_s.n == 10) check(ffmpeg_recorder_cancel(_s.recorder) == 0, "cancel");
        return false;
    }
    if (_s.event == undefined || _s.bad == "") return false;
    check(_s.event.type == FFmpegRecorderEventType.Cancelled && !file_exists("gmffmpeg_autotest_cancel.webm"), "the file is deleted", _s.event.type);
    check(string_pos("Error", _s.bad) == 1, "a file that cannot be written", _s.bad);
    directory_destroy("gmffmpeg_autotest_folder.webm");
    return true;
});
add("record what the game plays", 25, function(_s)
{
    var _now = get_timer() / 1000000;
    switch (_s.step)
    {
        case 0:
            _s.event = undefined; _s.started = undefined;
            var _o = new FFmpegRecorderOptions();
            _o.audio_capture = FFmpegAudioCapture.Game;
            _s.recorder = ffmpeg_recorder_start("gmffmpeg_autotest_game.wav", 0, 0, _o, method(_s, function(_e) { if (_e.type == FFmpegRecorderEventType.Started) started = _e; else event = _e; }));
            if (os_type != os_windows) { check(_s.recorder == FFmpegError.Unsupported, "capturing the game's sound is refused here", ffmpeg_last_error()); return true; }
            if (_s.recorder == FFmpegError.Unsupported) { skip("game sound: " + ffmpeg_last_error()); return true; }
            check(_s.recorder > 0, "starts", ffmpeg_last_error());
            _s.sound = ff_demo_make_sound(1, function(_t) { return 0.6 * sin(2 * pi * 440 * _t); });
            _s.step = 1;
            return false;
        case 1:
            if (_s.started == undefined) return false;
            if (_s.started.error != 0) { skip("game sound: " + _s.started.message); ffmpeg_recorder_cancel(_s.recorder); return true; }
            _s.began = _now; _s.step = 2; _s.played = false;
            return false;
        case 2:
            if (_now - _s.began > 0.5 && !_s.played) { _s.played = true; audio_play_sound(_s.sound.sound, 10, false, 0.8); }
            if (_now - _s.began < 2) return false;
            ffmpeg_recorder_finish(_s.recorder); _s.step = 3;
            return false;
        case 3:
            if (_s.event == undefined) return false;
            _s.step = 4;
            ffmpeg_sound_load("gmffmpeg_autotest_game.wav", method(_s, function(_sound, _r) { back = _sound; step = 5; }));
            return false;
        case 5:
            if (!check(_s.back != undefined && near(_s.back.duration, 2, 0.3), "length", _s.back == undefined ? "nothing" : string(_s.back.duration))) return true;
            var _at = onset(_s.back, 0.05);
            if (_at < 0) skip("game sound: recorded silence (no sound device in this session?)");
            else
            {
                var _m = measure(_s.back, _at + 0.2, 0.5);
                check(near(_m.hz, 440, 6), "the tone the game played", string(_m.hz) + " Hz, peak " + string(_m.peak) + ", at " + string(_at));
            }
            ffmpeg_sound_free(_s.back); ffmpeg_sound_free(_s.sound);
            return true;
    }
    return false;
});
add("shutdown", 15, function(_s)
{
    if (_s.step == 0)
    {
        _s.step = 1; _s.frames = 0;
        ffmpeg_player_open(ffmpeg_included_file("ffmpeg_test_h264.mp4"), ffmpeg_test_options(), function(_e) { });
        var _o = new FFmpegRecorderOptions(); _o.realtime = false;
        _s.recorder = ffmpeg_recorder_start("gmffmpeg_autotest_open.webm", 320, 240, _o, function(_e) { });
    }
    if (_s.frames < 5)
    {
        if (ffmpeg_recorder_is_frame_due(_s.recorder) && ffmpeg_recorder_add_surface(_s.recorder, draw_pattern(320, 240, _s.frames)) == 0) _s.frames++;
        return false;
    }
    if (_s.step == 1)
    {
        _s.step = 2;
        check(ffmpeg_get_open_count() == 2, "two things open", ffmpeg_get_open_count());
        var _bytes = buffer_create(4, buffer_fixed, 1), _memory = ffmpeg_memory_file_create(_bytes, 0, 4, "kept");
        buffer_delete(_bytes);
        ffmpeg_shutdown();
        check(ffmpeg_get_open_count() == 0, "shutdown closes them");
        check(ffmpeg_memory_file_free(_memory) == 0, "memory files stay");
        ffmpeg_probe("gmffmpeg_autotest_open.webm", method(_s, function(_r) { result = _r; }));
    }
    if (_s.result == undefined) return false;
    check(_s.result.success && near(_s.result.info.duration, 5 / 30, 0.04), "the recording was completed, and everything works again", _s.result.success ? string(_s.result.info.duration) : _s.result.message);
    return true;
});
