/// A little game (catch the falling lights) whose picture and sounds are recorded while it is played
recorder = -1;
saving = false;
paused = false;
kind = 0;
kinds = [{ name: "MP4", ext: ".mp4", width: 1280, height: 720 }, { name: "WebM", ext: ".webm", width: 960, height: 540 }, { name: "GIF", ext: ".gif", width: 480, height: 270 }];
message = "Press Record, play for a while, then Stop";
last_file = "";
last_picture = -1;
encoder = "";

lights = [];
sparks = [];
points = 0;
next_light = 0;
paddle = room_width / 2;
clock = 0;
notes = [];                     // one sound per step of a scale
var _scale = [523.25, 587.33, 659.25, 783.99, 880, 1046.5];
for (var _i = 0; _i < 6; _i++)
    notes[_i] = ff_demo_make_sound(0.5, method({ freq: _scale[_i] }, function(_t) { return 0.5 * exp(-_t * 9) * (sin(2 * pi * freq * _t) + 0.4 * sin(4 * pi * freq * _t)); }));
tune = undefined;               // the demo clip's music
tune_playing = -1;
tune_next = 0;
ffmpeg_sound_load(ffmpeg_included_file("ffmpeg_demo.mp4"), method({ page: id }, function(_sound, _result)
{
    if (_sound == undefined) return;
    if (!instance_exists(page)) { ffmpeg_sound_free(_sound); return; }
    page.tune = _sound;
    page.tune_playing = audio_play_sound(_sound.sound, 10, true, 0.5);
}));

start = function()
{
    var _k = kinds[kind], _o = new FFmpegRecorderOptions();
    _o.audio = _k.ext != ".gif";
    _o.frame_rate = _k.ext == ".gif" ? 15 : 30;
    _o.title = "GMFFmpeg demo";
    var _name = "recording_" + string(date_current_datetime() * 86400 mod 100000000 div 1) + _k.ext;
    recorder = ffmpeg_recorder_start(_name, _k.width, _k.height, _o, method(self, on_event));
    if (recorder < 0) { message = ffmpeg_last_error(); return; }
    paused = false;
    message = "starting...";
};

on_event = function(_event)
{
    switch (_event.type)
    {
        case FFmpegRecorderEventType.Started:
            encoder = _event.video_encoder + (_event.hardware ? " (GPU)" : " (CPU)") + (_event.audio_encoder != "" ? " + " + _event.audio_encoder : "");
            message = "recording with " + encoder;
            // the music was already playing: put the rest of it into the file from where it is now
            if (tune != undefined && kinds[kind].ext != ".gif")
            {
                var _at = floor(audio_sound_get_track_position(tune_playing) * tune.sample_rate) * 2 * tune.channels;
                ffmpeg_recorder_mix_audio(recorder, tune.buffer, _at, tune.bytes - _at, FFmpegSampleFormat.S16, tune.sample_rate, tune.channels, 0.5, 0);
                tune_next = (tune.bytes - _at) / (tune.sample_rate * 2 * tune.channels);
            }
            break;
        case FFmpegRecorderEventType.Finished:
            saving = false;
            last_file = filename_name(_event.path);
            message = last_file + ": " + ff_demo_time(_event.duration) + ", " + ff_demo_size(_event.bytes) + ", " + string(_event.frames) + " pictures, " + encoder;
            ffmpeg_thumbnail_surface(last_file, _event.duration / 2, 240, 135, method({ page: id }, function(_surface, _result)
            {
                if (!instance_exists(page)) { if (surface_exists(_surface)) surface_free(_surface); return; }
                if (surface_exists(page.last_picture)) surface_free(page.last_picture);
                page.last_picture = _surface;
            }));
            break;
        case FFmpegRecorderEventType.Error:
            saving = false;
            recorder = -1;
            message = _event.message;
            break;
    }
};
