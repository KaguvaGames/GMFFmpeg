# The exact sources every FFmpeg library in this repository was built from (all unmodified).
# sha256 sums are checked by fetch_sources.sh.
FFMPEG_VERSION=8.1.4
FFMPEG_URL="https://ffmpeg.org/releases/ffmpeg-$FFMPEG_VERSION.tar.xz"
LIBVPX_VERSION=1.16.0                                   # BSD-3: VP8 / VP9 encoding, VP9 with alpha
LIBVPX_URL="https://github.com/webmproject/libvpx/archive/refs/tags/v$LIBVPX_VERSION.tar.gz"
OPUS_VERSION=1.6.1                                      # BSD-3: Opus encoding
OPUS_URL="https://downloads.xiph.org/releases/opus/opus-$OPUS_VERSION.tar.gz"
DAV1D_VERSION=1.5.5                                     # BSD-2: AV1 decoding
DAV1D_URL="https://downloads.videolan.org/pub/videolan/dav1d/$DAV1D_VERSION/dav1d-$DAV1D_VERSION.tar.xz"
ZLIB_VERSION=1.3.1                                      # zlib licence: PNG and compressed headers (Windows, Linux)
ZLIB_URL="https://github.com/madler/zlib/releases/download/v$ZLIB_VERSION/zlib-$ZLIB_VERSION.tar.gz"
NVHEADERS_VERSION=12.2.72.0                             # MIT: headers only, NVIDIA's driver is loaded at run time
NVHEADERS_URL="https://github.com/FFmpeg/nv-codec-headers/releases/download/n$NVHEADERS_VERSION/nv-codec-headers-$NVHEADERS_VERSION.tar.gz"

# build tools (not shipped)
NASM_VERSION=2.16.03
NASM_URL="https://www.nasm.us/pub/nasm/releasebuilds/$NASM_VERSION/nasm-$NASM_VERSION.tar.xz"
LLVM_MINGW_VERSION=20261202
LLVM_MINGW_URL="https://github.com/mstorsjo/llvm-mingw/releases/download/$LLVM_MINGW_VERSION/llvm-mingw-$LLVM_MINGW_VERSION-ucrt-macos-universal.tar.xz"
ZIG_VERSION=0.17.1
ZIG_URL="https://ziglang.org/download/$ZIG_VERSION/zig-aarch64-macos-$ZIG_VERSION.tar.xz"
NDK_VERSION=r27c
NDK_URL="https://dl.google.com/android/repository/android-ndk-$NDK_VERSION-darwin.zip"
