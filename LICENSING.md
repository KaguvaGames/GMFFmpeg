# What a game must do to ship GMFFmpeg

This page explains how GMFFmpeg was put together and what its licences ask for. It is not legal advice: for a
commercial release, have someone qualified check the patents part for the countries you sell in.

There are two separate questions: the **copyright licence** of the code (easy to comply with, everyone has to) and the
**patents** on some video formats (avoidable by choosing formats).

## 1. The code: LGPL 2.1 or later

| Part | Licence | Where it is |
|---|---|---|
| GMFFmpeg itself (`GMFFmpeg.dll`, `libGMFFmpeg.*`, the GML) | free with credit | `LICENSE` |
| FFmpeg 8.1.4 (avutil, avcodec, avformat, avfilter, swscale, swresample) | LGPL 2.1 or later | separate DLL / dylib / so files; one embedded dynamic framework on iOS |
| libvpx 1.16.0, Opus 1.6.1 | BSD 3-clause | inside FFmpeg's avcodec |
| dav1d 1.5.5 | BSD 2-clause | inside FFmpeg's avcodec |
| zlib 1.3.1 (Windows, Linux) | zlib | inside FFmpeg's libraries |
| nv-codec-headers (Windows, Linux) | MIT | headers only; NVIDIA's driver is loaded at run time |
| miniaudio | public domain or MIT-0 | inside `GMFFmpeg` |

FFmpeg has **two small changes**, both in `tools/ffmpeg/patches/` and both in files that only the Android libraries contain:
`mediacodec_never_hang.patch` (2026-12-12) and `mediacodecenc_stride.patch` (2026-12-22, the phone encoder's row width).
On every other platform it is unmodified. It was configured without `--enable-gpl`, `--enable-nonfree` and `--enable-version3`. It holds
no x264, x265, FDK-AAC or any other GPL or non-free code. `ffmpeg_get_license()` returns FFmpeg's own answer
("LGPL version 2.1 or later") and `ffmpeg_get_configuration()` the exact configure line; the autotest checks both.

Your game's own code and assets stay yours and closed. The LGPL asks for this:

1. **Say that the game uses FFmpeg**, where players see it (credits or an "about" page) and in the files you ship.
   If the game shows copyright notices while running, FFmpeg's has to be among them. This text is enough:

   > This software uses libraries from the FFmpeg project (https://ffmpeg.org) under the LGPL version 2.1 or later,
   > with libvpx, Opus and dav1d. FFmpeg is Copyright (c) the FFmpeg developers. Its licence is in the file
   > COPYING.LGPLv2.1; the source code it was built from is at: *<your address>*

2. **Ship the licence texts** with the game: `COPYING.LGPLv2.1`, `LICENSE.libvpx`, `LICENSE.opus`, `LICENSE.dav1d` and
   `LICENSE.zlib` from `source/third_party/ffmpeg/`. Adding them to the included files works on every platform.

3. **Offer FFmpeg's source code**, the exact version these libraries were built from. Put these on your own web space
   and name the address in the notice, for as long as you distribute the game:
   - the archives `tools/ffmpeg/fetch_sources.sh` downloads (versions and checksums: `versions.sh`, `SHA256SUMS`);
   - this repository's `tools/ffmpeg/` folder, which holds the build scripts, the configure flags and the patches for Android.

   Linking to ffmpeg.org alone is not the same thing: the duty to provide the source is yours, not theirs.

4. **Let players replace the libraries.** They are separate files next to the game for this reason. Don't merge them
   into your program, don't encrypt them, and don't add a check that refuses a changed FFmpeg.

5. **Don't forbid it in your EULA.** Your terms must allow changing the library for the player's own use, and reverse
   engineering to debug such changes. A blanket "no reverse engineering" clause needs an exception, for example:
   *"except as permitted by the licences of the open-source components"*.

6. **If you change FFmpeg**, publish your changed source too, and say that and when you changed it.

### Platform notes

- **Windows, macOS, Linux:** the files sit next to the game. Nothing else to do.
- **Android:** the `.so` files are in the APK or AAB. Someone can repackage and re-sign it with their own FFmpeg.
- **iOS:** FFmpeg is one dynamic framework (`FFmpeg.framework`). An app from the App Store can't be changed by its
  user, and whether Apple's terms fit point 4 is disputed. Many published apps use LGPL FFmpeg as a dynamic
  framework, but this is a risk you decide on. The cautious way is to offer, on request, what is needed to relink
  the app (its object files), or to leave GMFFmpeg out of the iOS version.
- **Stores and DRM:** wrappers that encrypt or verify every file can conflict with point 4. Leave FFmpeg's files out.

## 2. Patents: H.264, HEVC, AAC

A copyright licence does not cover patents, and FFmpeg gives none. In short:

| Format | Patent position | What GMFFmpeg does |
|---|---|---|
| VP8, VP9, AV1, Opus, Vorbis, FLAC, GIF, PNG | Their developers offer them royalty-free. (Some companies run pools that claim patents on VP9, AV1 and Opus; their developers dispute it.) | Decodes all of them. Encodes VP8, VP9, Opus, FLAC and GIF in software, AV1 only in hardware |
| **H.264 (AVC)** | Licensed by a patent pool (Via LA) and others. Patents are expiring, at different dates per country | Decodes it in software or hardware. Encodes it **only** with the operating system's or the graphics driver's encoder |
| **HEVC (H.265)** | Several pools and single owners; the most complicated one | The same as H.264 |
| **AAC** | Licensed by a patent pool (Via LA); the basic patents are old | Decodes and encodes it in software |
| MP3, MPEG-1, MPEG-2, MPEG-4 Part 2 | Expired, or nearly everywhere | Decodes them; encodes MPEG-4 Part 2 |

**Why there is no software H.264 encoder:** the usual ones are x264 (GPL: it would force the whole game under the GPL)
and OpenH264 (Cisco covers the patent fees only for the binary that each user's machine downloads from Cisco itself).
So recording H.264 uses NVIDIA NVENC or Windows Media Foundation on Windows, VideoToolbox on macOS and iOS,
MediaCodec on Android and NVENC on Linux. Where none exists, `FFmpegVideoCodec.Auto` falls back to MPEG-4 Part 2 for
.mp4, and asking for H.264 by name fails with `EncoderUnavailable`.

Using the system's encoder means that its maker has dealt with the encoder itself. It does **not** automatically
cover what you do with the videos: the terms of these encoders usually speak of personal and non-commercial use.

### The simple way out

Use **WebM with VP9 (or VP8) and Opus** for the videos you ship, and record to `.webm`. Then no format in your game
needs a patent licence, on any platform. To also leave the H.264, HEVC and AAC *code* out of the game:

1. In `tools/ffmpeg/configure_flags.sh`, remove `h264`, `hevc`, `aac` and `aac_latm` from `DECODERS`, and `aac` from
   `ENCODERS` (also the matching parsers and bitstream filters). In `build.sh`, remove the h264 and hevc entries.
2. Run `fetch_sources.sh` and `build_all.sh` on a Mac.

The libraries get smaller, and opening such a file then fails with `UnsupportedFormat`.

### If you ship or record H.264 / AAC

Read the pools' current terms before release. Via LA's H.264 licence has had a free tier for small numbers of copies,
but the terms, the tiers and the dates change, so check them at the source: https://www.via-la.com.
