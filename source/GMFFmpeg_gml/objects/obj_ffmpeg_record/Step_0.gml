var _dt = min(0.1, delta_time / 1000000);
clock += _dt;
var _want = clamp(mouse_x, 70, room_width - 70);
if (keyboard_check(vk_left) || keyboard_check(vk_right)) _want = clamp(paddle + (keyboard_check(vk_right) - keyboard_check(vk_left)) * 900 * _dt, 70, room_width - 70);
paddle = lerp(paddle, _want, 1 - exp(-18 * _dt));

next_light -= _dt;
if (next_light <= 0)
{
    next_light = 0.55;
    array_push(lights, { px: random_range(80, room_width - 80), py: -20, vy: random_range(220, 340), hue: random(255), step: irandom(5) });
}
for (var _i = array_length(lights) - 1; _i >= 0; _i--)
{
    var _l = lights[_i];
    _l.py += _l.vy * _dt;
    if (_l.py > 640 && _l.py < 690 && abs(_l.px - paddle) < 85)
    {
        points++;
        ffmpeg_sound_play(notes[_l.step], recorder, 0.7);      // heard now, and put into the recording at the same moment
        repeat (18) array_push(sparks, { px: _l.px, py: 645, vx: random_range(-260, 260), vy: random_range(-420, -60), hue: _l.hue, life: 1 });
        array_delete(lights, _i, 1);
    }
    else if (_l.py > 760) array_delete(lights, _i, 1);
}
for (var _i = array_length(sparks) - 1; _i >= 0; _i--)
{
    var _p = sparks[_i];
    _p.vy += 700 * _dt; _p.px += _p.vx * _dt; _p.py += _p.vy * _dt; _p.life -= 1.4 * _dt;
    if (_p.life <= 0) array_delete(sparks, _i, 1);
}

// The music starts over: so does it in the file
if (recorder > 0 && !paused && tune_next > 0)
{
    tune_next -= _dt;
    if (tune_next <= 0)
    {
        ffmpeg_recorder_mix_audio(recorder, tune.buffer, 0, tune.bytes, FFmpegSampleFormat.S16, tune.sample_rate, tune.channels, 0.5, 0);
        tune_next = tune.duration;
    }
}
