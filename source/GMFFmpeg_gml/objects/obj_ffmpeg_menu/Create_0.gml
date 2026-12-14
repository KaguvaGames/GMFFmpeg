/// The demo's first page. The clip plays silently behind the menu
backdrop = -1;
if (ffmpeg_is_supported())
{
    var _o = new FFmpegPlayerOptions();
    _o.loop = true;
    _o.audio = false;
    backdrop = ffmpeg_player_open(ffmpeg_included_file("ffmpeg_demo.mp4"), _o, function(_event) { });
}
