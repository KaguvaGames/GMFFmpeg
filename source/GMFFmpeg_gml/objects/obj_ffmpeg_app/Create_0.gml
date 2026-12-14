/// The demo's persistent controller (first instance of the first room)
global.ff_message = ffmpeg_is_supported() ? "" : "GMFFmpeg does not run on this platform";
global.ff_open = "";            // what the player page opens first ("" = the demo clip)
global.ff_crash = "";
exception_unhandled_handler(function(_e)
{
    show_debug_message("GMFFmpeg demo: " + _e.longMessage);
    if (!GMFFMPEG_AUTOTEST) return 0;
    var _f = file_text_open_append("gmffmpeg_autotest_log.txt");
    file_text_write_string(_f, "CRASH " + _e.longMessage);
    file_text_close(_f);
    return 1;
});
randomise();
display_set_gui_size(1280, 720);
started = false;
