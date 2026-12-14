if (done) exit;
if (index >= array_length(tests) || !ffmpeg_is_supported())
{
    done = true;
    if (!ffmpeg_is_supported())
    {
        check(ffmpeg_player_play(1) == FFmpegError.Unsupported && ffmpeg_player_open("x.mp4", undefined, function(_e) { }) == FFmpegError.Unsupported, "not supported here: every call says so");
        check(ffmpeg_recorder_start("x.mp4", 64, 64, undefined, function(_e) { }) == FFmpegError.Unsupported && ffmpeg_player_get_surface(1) == -1, "recorder and surface too");
    }
    log("RESULT " + string(passed) + " passed, " + string(failed) + " failed, " + string(skipped) + " skipped in " + string((current_time - begun) / 1000) + " s");
    if (GMFFMPEG_AUTOTEST && ffmpeg_is_supported()) instance_create_depth(0, 0, 0, obj_ffmpeg_tour);
    exit;
}
var _t = tests[index];
if (st == undefined)
{
    log("---- " + _t.name);
    st = { step: 0, result: undefined, seeked: false, paused: false, back: undefined, note: "" };
    test_frames = 0;
    test_began = current_time;
}
test_frames++;
var _over = _t.run(st);
if (!_over && current_time - test_began > _t.seconds * 1000)
{
    check(false, _t.name + ": no answer after " + string(_t.seconds) + " s", "step " + string(st.step) + ", " + string(test_frames) + " frames, " + st.note + " " + ffmpeg_last_error());
    ffmpeg_shutdown();   // what it left open must not disturb the next tests
    _over = true;
}
if (_over) { st = undefined; index++; }
