/// Draw GUI End, after everything else (depth): the frame is complete
var _t = (current_time - began) / 1000;
switch (stage)
{
    case 0: if (_t > 0.3) { screen_save("gmffmpeg_autotest_tests.png"); room_goto(rm_ffmpeg_menu); next(); } break;
    case 1: if (_t > 3) { screen_save("gmffmpeg_autotest_menu.png"); room_goto(rm_ffmpeg_player); next(); } break;
    case 2:
        if (_t > 2) obj_ffmpeg_player.facts = true;
        if (_t > 5) { screen_save("gmffmpeg_autotest_player.png"); with (obj_ffmpeg_player) { facts = false; open_file("ffmpeg_test_vp9_alpha.webm"); } next(); }
        break;
    case 3: if (_t > 2.5) { screen_save("gmffmpeg_autotest_player_alpha.png"); room_goto(rm_ffmpeg_record); next(); } break;
    case 4:
        if (_t > 1 && obj_ffmpeg_record.recorder < 0) with (obj_ffmpeg_record) start();
        if (_t > 5) { screen_save("gmffmpeg_autotest_record.png"); with (obj_ffmpeg_record) { ffmpeg_recorder_finish(recorder); recorder = -1; saving = true; } next(); }
        break;
    case 5: if (_t > 2) { screen_save("gmffmpeg_autotest_recorded.png"); global.ff_open = obj_ffmpeg_record.last_file; room_goto(rm_ffmpeg_player); next(); } break;
    case 6:
        if (_t > 2.5)
        {
            screen_save("gmffmpeg_autotest_replay.png");
            var _f = file_text_open_append("gmffmpeg_autotest_log.txt");
            file_text_write_string(_f, "TOUR done: " + global.ff_open);
            file_text_writeln(_f);
            file_text_close(_f);
            if (global.ff_open != "") file_delete(global.ff_open);
            next();
        }
        break;
    case 7: game_end(); stage = 8; break;
}
