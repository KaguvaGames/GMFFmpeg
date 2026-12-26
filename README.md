# GMFFmpeg

Play and record video in GameMaker with [FFmpeg](https://ffmpeg.org)'s libraries.

- **Play** MP4, MOV, MKV, WebM, GIF, MP3, OGG, FLAC and more, from a file, a web address or a buffer. Files open and decode
  on worker threads, on the GPU's video unit where that helps. The picture is a normal surface; the sound stays in sync.
- **Seek** to the exact picture, step, loop without a gap, change the speed (the sound keeps its pitch), transparent videos.
- **Record** any surface plus sound to MP4, MOV, MKV, WebM or GIF while the game runs, or frame by frame.
- **Read** metadata, chapters, thumbnails, covers, and whole sound tracks as GameMaker sounds.

FFmpeg is an LGPL-only build, linked dynamically. **Before you release a game with it, read [LICENSING.md](LICENSING.md)**:
what to credit and ship, and the patent position of H.264, HEVC and AAC.

When you only need to play an MP4 in the simplest way, GameMaker's own `video_open` adds no files to your game.

## When to use it

**A good choice for:**

- Videos in many formats (MKV, WebM, MOV, GIF), with exact seeking, speed changes and transparency.
- Tools that record any surface with sound to a file, frame by frame if needed, or read covers and thumbnails.

**Better with something else:**

- Playing one MP4 in the simplest way: GameMaker's own video_open adds no files to your game.
- Short clips of gameplay to share: GMGameplayClips is smaller, keeps the last seconds and also works in browsers.
- Web games: it does nothing there. Commercial games should also read its notes on H.264, HEVC and AAC patents.

## Quick start

Copy the extension `GMFFmpeg`, the scripts `GMFFmpeg_API` and `GMFFmpeg_Tools`, the shaders `shd_ffmpeg_yuv` and
`shd_ffmpeg_pack`, and the GM-ExtensionCore resources it depends on into your project (or export them as a local package).

Play a video from the included files:

```gml
// Create
video = ffmpeg_player_open(ffmpeg_included_file("intro.webm"), undefined, function(_e)
{
    if (_e.type == FFmpegPlayerEventType.Ended) room_goto(rm_menu);
    if (_e.type == FFmpegPlayerEventType.Error) show_debug_message("video: " + _e.message);
});

// Draw GUI
ffmpeg_player_draw(video, 0, 0, display_get_gui_width(), display_get_gui_height());

// Clean Up
ffmpeg_player_close(video);
```

Record the game:

```gml
// start
var _o = new FFmpegRecorderOptions();
_o.frame_rate = 30;
_o.audio = true;
recorder = ffmpeg_recorder_start("clip.mp4", 1280, 720, _o, function(_e)
{
    if (_e.type == FFmpegRecorderEventType.Finished) show_debug_message("saved " + _e.path);
    if (_e.type == FFmpegRecorderEventType.Error)    show_debug_message("recording: " + _e.message);
});

// Draw GUI End, every frame: takes a picture only when one is due
ffmpeg_recorder_add_surface(recorder, application_surface);

// play a sound and put it into the recording too
ffmpeg_sound_play(snd, recorder);

// stop: the file is complete at the Finished event
ffmpeg_recorder_finish(recorder);
```

## How it works

Functions that create something return a handle above 0 or a negative `FFmpegError`; functions that change something
return an `FFmpegError` (`Ok` = 0). `ffmpeg_last_error()` explains the last failure in words. Callbacks run on the game
thread, at the start of a later frame.

**Paths** can be a web address, an absolute path, or a relative name: looked for in the save folder, then among the
included files. Always wrap included files in `ffmpeg_included_file()`: on Android they are packed inside the APK, and it
puts them in memory. Recordings go to the save folder.

**Pictures.** `ffmpeg_player_get_surface` uploads a picture only when a new one is due and converts its colours in a
shader. Call it (or `ffmpeg_player_draw`) in a Draw event. The surface belongs to the player: don't free it.

**Sound** plays on its own audio device beside GameMaker's, and is the clock the pictures follow. `audio_master_gain`
does not change it: use `ffmpeg_player_set_volume`. If no audio device opens, the video plays silent and its Opened
event has `error = FFmpegError.AudioDeviceFailed`.

**GPU or CPU.** `FFmpegHardware.Auto` decodes on the GPU from 1280x720 up, and on the CPU below that, where copying the
picture back costs more than it saves. `ffmpeg_player_get_stats` says which one is used.

## Functions

The `GMFFmpeg_Tools` script (what most games need):

| Function | |
|---|---|
| `ffmpeg_included_file(name)`, `ffmpeg_included_file_free(name)` | A path to an included file that works on every platform |
| `ffmpeg_player_draw(player, x, y, [width], [height], [fit], [alpha])` | Draws the video in a box (`FFmpegFit`) |
| `ffmpeg_player_get_surface(player)` | The picture as a surface, -1 before the first one |
| `ffmpeg_player_open_buffer(buffer, options, callback)` | Plays a file that is in a buffer |
| `ffmpeg_thumbnail_surface(path, seconds, max_width, max_height, callback)` | A picture or a song's cover as a surface that is yours |
| `ffmpeg_recorder_add_surface(recorder, surface)` | Records a surface when a picture is due, scaled to the video's size |
| `ffmpeg_sound_load(path, callback)`, `ffmpeg_sound_play(sound, [recorder], [gain])`, `ffmpeg_sound_free(sound)` | Any sound file as a GameMaker sound, also into a recording |

The extension:

| Group | Functions (all start with `ffmpeg_`) |
|---|---|
| General | `is_supported`, `get_version`, `get_license`, `get_configuration`, `last_error`, `set_log_level`, `set_folders`, `get_open_count`, `shutdown`, `find_video_encoder` |
| Memory files | `memory_file_create`, `memory_file_free` |
| Player | `player_open`, `player_close`, `player_play`, `player_pause`, `player_seek`, `player_step`, `player_get_state`, `player_get_position`, `player_get_duration`, `player_set_/get_playback_rate`, `player_set_/get_loop`, `player_set_/get_volume`, `player_get_info`, `player_get_stats` |
| Player, raw pictures | `player_update`, `player_get_frame_info`, `player_read_frame`, `player_read_frame_rgba` |
| Files | `probe`, `thumbnail`, `image_read`, `image_free`, `audio_clip_load`, `audio_clip_read`, `audio_clip_free` |
| Recorder | `recorder_start`, `recorder_finish`, `recorder_cancel`, `recorder_is_open`, `recorder_set_paused`, `recorder_is_frame_due`, `recorder_get_pixel_format`, `recorder_get_width`, `recorder_get_height`, `recorder_add_frame`, `recorder_add_audio`, `recorder_mix_audio`, `recorder_get_stats` |

Every function, option, event field and enum is described in
[spec.gmidl](source/GMFFmpeg_gml/extensions/GMFFmpeg/source/spec.gmidl).

## Formats

| | Play | Record |
|---|---|---|
| Files | MP4, MOV, MKV, WebM, AVI, FLV, MPEG-TS/PS, HLS, OGG, MP3, AAC, WAV, AIFF, CAF, FLAC, WMA, GIF, APNG | MP4, MOV, MKV, WebM, GIF, M4A, OGG, WAV, FLAC |
| Video | H.264, HEVC, AV1, VP9, VP8 (with transparency), MPEG-1/2/4, Theora, ProRes, MJPEG, GIF | VP9, VP8 (with transparency), MPEG-4 and GIF everywhere; H.264, HEVC and AV1 only where the system or GPU has an encoder |
| Sound | AAC, MP3, Opus, Vorbis, FLAC, ALAC, AC-3, WMA, PCM | AAC, Opus, FLAC, PCM |

`ffmpeg_find_video_encoder(FFmpegVideoCodec.H264, FFmpegHardware.Auto)` tells whether this machine can record H.264.
With the default codec, `.mp4` uses H.264 where it can and MPEG-4 Part 2 otherwise: that plays in VLC, but not in
browsers. `.webm` records the same way everywhere.

## Platforms: what it adds and what was tested

Sizes are FFmpeg plus GMFFmpeg for one architecture (macOS: both); "zipped" is about what a download grows by.

| Platform | Adds | Zipped | Tested (2026-12-12) |
|---|---|---|---|
| Windows x64 | 18.3 MB | 7 MB | Autotest: **490 passed**, 0 failed, 2 skipped (Windows 10, GTX 1050); the web address test, skipped here, passed the day before. Recording the whole game sound needs a newer Windows and was not tested |
| macOS (Intel + Apple) | 30.5 MB | 12.4 MB | Autotest: **490 passed**, 0 failed, 1 skipped (Apple M1); the web address test, skipped here, passed the day before. The Intel half is built, not run |
| iOS | about 13 MB | about 6 MB | Real iPhone 13: autotest **487 passed**, 0 failed (2026-12-22). Simulator (iOS 27, arm64): 481 passed, 3 failed, 1 skipped with an older build; the 3 need a higher frame rate than the simulator reaches |
| Android arm64 / armv7 / x86_64 | 13.7 / 10.2 / 18.2 MB | 6.1 / 5.3 / 6.7 MB | Real Pixel 9 (its own Exynos encoders): autotest **466 passed**, 0 failed, 1 skipped (web address) (2026-12-22). Android 15 emulator (arm64): the same 466/0/1. The armv7 and x86_64 libraries are built, not run |
| Linux x64 (glibc 2.28) | 17.0 MB | 6.6 MB | Ubuntu 24.04 in a virtual machine: best run 426 passed, 2 failed, 0 skipped; with the latest build 425 passed, 3 failed. Every check passed in at least one run, but no run passed them all: they need pictures often, and the machine drew only 1 to 2 frames a second. NVIDIA decoding and recording not tested |
| HTML5 | nothing | - | Every call answers "not supported" (checked in Edge) |

On Android, delete the folders in `AndroidSource/libs` for architectures your game does not export: all three go into
the APK otherwise, and a device may then pick one that GameMaker's own library is missing from.

### Encoders and decoders per platform

| Platform | GPU decoding | H.264 / HEVC recording |
|---|---|---|
| Windows | Direct3D 11 | NVENC, else Media Foundation |
| macOS, iOS | VideoToolbox | VideoToolbox |
| Android | MediaCodec | MediaCodec |
| Linux | NVDEC | NVENC only |
| HTML5 | not supported: `ffmpeg_is_supported()` is false and every call returns `FFmpegError.Unsupported` | |

## Limits

- **iOS 27 and Xcode 27:** an app made by GameMaker 2024.14 and linked with the iOS 27 SDK stops at start on iOS 27,
  in UIKit's check for UIScene support, which that runtime lacks. `tools/mac/ios_sim.sh` works around it for the simulator only.
- **Android GPU recording:** FFmpeg 8.1 copied pictures into the phone's encoder as if each row were exactly the picture's
  width; phone encoders that want wider rows (the Pixel 9's) recorded skewed pictures. `tools/ffmpeg/patches/mediacodecenc_stride.patch`
  fixes it in the Android libraries.
- **Android GPU decoding** falls back to the CPU after 3 seconds if the device's decoder never answers (the emulator's
  H.264 decoder does not). Until then the player shows no picture.
- **HTTPS** works on Windows, macOS and iOS. On Android and Linux only `http://` does: download the file with
  `http_get_file` first and play it from the save folder.
- **Android** needs the Internet permission for web addresses and the Record Audio permission for the microphone
  (Game Options). **iOS** needs a microphone usage text for the microphone.
- **Recording the game's whole sound** (`FFmpegAudioCapture.Game`) needs Windows 11 or Server 2022 (build 20348).
  Elsewhere, put sounds into the recording with `ffmpeg_sound_play` or `ffmpeg_recorder_mix_audio`. If the capture can't
  start, the recording goes on without it and the Started event says why.
- **HDR** videos play, but without tone mapping: they look pale.
- **AV1** recording needs a GPU that can encode it; there is no software AV1 encoder in the build.
- **Large videos** need a computer that is not busy. With the CPU free, 1080p at 60 fps and 4K at 30 fps played with at most
  one dropped picture on both test machines (Windows: GTX 1050; Mac: M1). With the Windows PC's CPU full of other
  work, 1080p60 dropped 43 pictures in 4 seconds and 4K dropped 70. Late pictures are dropped; the sound goes on.
- No subtitles, no streaming output (RTMP), no DRM.

## Building

| | |
|---|---|
| FFmpeg, all platforms, on a Mac | `bash tools/ffmpeg/fetch_sources.sh`, then `bash tools/ffmpeg/build_all.sh` (into `~/ffbuild`) |
| GMFFmpeg for Android, Linux and iOS, on a Mac | `bash tools/mac/build_targets.sh android linux ios` |
| Regenerate the GML and glue after changing `spec.gmidl` | `bash tools/mac/extgen.sh` (also runs `tools/patch_after_extgen.py`) |
| Windows: build and autotest | `tools/windows/ffmpeg_build.ps1`, `tools/windows/ffmpeg_task.ps1` |
| macOS: build and autotest | `bash tools/mac/ffmpeg_run_mac.sh` |
| Linux: build on Ubuntu instead | `cmake --preset linux-clang-x64-release`, then `cmake --build --preset linux-clang-x64-release` in the extension's `source` folder |
| iOS simulator: build and autotest | `bash tools/mac/ios_sim.sh` |
| Android APK | `tools/android/build_android.ps1` |
| HTML5 check | `bash tools/web/run_web.sh` |

The demo project has a video player, a "record gameplay" page and the autotests. `GMFFMPEG_TEST_URL` and
`GMFFMPEG_TEST_MORE` (paths separated by `|`) add web addresses and large videos to the tests.

## Support

GMFFmpeg is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMFFmpeg: free to use, also in games you sell. Your game's credits must say "Uses GMFFmpeg by Kaguva Games". See [LICENSE](LICENSE).
FFmpeg is LGPL 2.1 or later. See [LICENSING.md](LICENSING.md) and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
