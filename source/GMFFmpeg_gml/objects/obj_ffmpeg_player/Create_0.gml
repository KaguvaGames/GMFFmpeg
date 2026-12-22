/// A video player: play, pause, step, search, speed, volume, loop, thumbnails, facts about the file
player = -1;
opened = false;
file = "";
error = "";
drag = false;
resume = false;                 // dragging the bar paused it
volume = GMFFMPEG_AUTOTEST && (os_type == os_android || os_type == os_ios) ? 0 : 0.8;   // the autotest on a phone is silent
rate = 1;
loop = true;
facts = false;
thumbs = [];                    // surfaces along the bar
thumb_job = 0;

// The included clips, then what was recorded with the other page
files = ["ffmpeg_demo.mp4", "ffmpeg_test_h264.mp4", "ffmpeg_test_vp9_alpha.webm", "ffmpeg_test_av1.mkv", "ffmpeg_test_hevc.mov", "ffmpeg_test_cover.mp3"];
var _f = file_find_first("recording_*", fa_none);
while (_f != "" && array_length(files) < 13) { array_push(files, _f); _f = file_find_next(); }
file_find_close();

free_thumbs = function()
{
    for (var _i = 0; _i < array_length(thumbs); _i++) if (surface_exists(thumbs[_i])) surface_free(thumbs[_i]);
    thumbs = [];
    thumb_job++;
};

open_file = function(_path)
{
    if (player > 0) ffmpeg_player_close(player);
    free_thumbs();
    opened = false;
    error = "";
    file = _path;
    var _o = new FFmpegPlayerOptions();
    _o.loop = loop;
    _o.volume = volume;
    _o.playback_rate = rate;
    player = ffmpeg_player_open(ffmpeg_included_file(_path), _o, method(self, on_event));
    if (player < 0) error = ffmpeg_last_error();
};

on_event = function(_event)
{
    if (_event.player != player) return;
    switch (_event.type)
    {
        case FFmpegPlayerEventType.Opened:
            opened = true;
            if (_event.info.has_video && _event.info.duration > 0) ask_thumb(0, _event.info.duration);
            break;
        case FFmpegPlayerEventType.Error:
            error = _event.message;
            break;
    }
};

/// Eight small pictures along the bar, one after the other
ask_thumb = function(_index, _duration)
{
    ffmpeg_thumbnail_surface(ffmpeg_included_file(file), _duration * (_index + 0.5) / 8, 160, 90,
        method({ page: id, job: thumb_job, index: _index, duration: _duration }, function(_surface, _result)
    {
        if (!instance_exists(page) || page.thumb_job != job) { if (surface_exists(_surface)) surface_free(_surface); return; }
        page.thumbs[index] = _surface;
        if (_result.success && index < 7) page.ask_thumb(index + 1, duration);
    }));
};

open_file(global.ff_open != "" ? global.ff_open : files[0]);
