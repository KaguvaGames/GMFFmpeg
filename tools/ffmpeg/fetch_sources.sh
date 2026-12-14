#!/bin/bash
# Downloads the pinned sources and build tools into $GMFF_WORK (default ~/ffbuild) and unpacks them.
# Run on a Mac. A file whose sha256 differs from SHA256SUMS stops the script.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/versions.sh"
WORK="${GMFF_WORK:-$HOME/ffbuild}"; DL="$WORK/dl"; SRC="$WORK/src"; TOOLS="$WORK/tools"
mkdir -p "$DL" "$SRC" "$TOOLS"
get() { # url file
  [ -f "$DL/$2" ] || { echo "downloading $2"; curl -fsSL --retry 3 -o "$DL/$2.part" "$1"; mv "$DL/$2.part" "$DL/$2"; }
  local sum want; sum=$(shasum -a 256 "$DL/$2" | cut -d' ' -f1)
  want=$(grep " $2\$" "$HERE/SHA256SUMS" 2>/dev/null | cut -d' ' -f1 || true)
  if [ -z "$want" ]; then echo "$sum $2" >> "$HERE/SHA256SUMS"
  elif [ "$want" != "$sum" ]; then echo "CHECKSUM MISMATCH: $2"; exit 1; fi
}
unpack() { [ -d "$3" ] || { mkdir -p "$3.tmp"; tar xf "$DL/$1" -C "$3.tmp" --strip-components="$2"; mv "$3.tmp" "$3"; }; }
get "$FFMPEG_URL" ffmpeg-$FFMPEG_VERSION.tar.xz;       unpack ffmpeg-$FFMPEG_VERSION.tar.xz 1 "$SRC/ffmpeg"
for p in "$HERE"/patches/*.patch; do   # our only changes to FFmpeg (two files that are compiled for Android alone)
  if ! patch -d "$SRC/ffmpeg" -p1 -R --dry-run -s -f < "$p" >/dev/null 2>&1; then patch -d "$SRC/ffmpeg" -p1 -N < "$p"; fi
done
get "$LIBVPX_URL" libvpx-$LIBVPX_VERSION.tar.gz;       unpack libvpx-$LIBVPX_VERSION.tar.gz 1 "$SRC/libvpx"
get "$OPUS_URL" opus-$OPUS_VERSION.tar.gz;             unpack opus-$OPUS_VERSION.tar.gz 1 "$SRC/opus"
get "$DAV1D_URL" dav1d-$DAV1D_VERSION.tar.xz;          unpack dav1d-$DAV1D_VERSION.tar.xz 1 "$SRC/dav1d"
get "$ZLIB_URL" zlib-$ZLIB_VERSION.tar.gz;             unpack zlib-$ZLIB_VERSION.tar.gz 1 "$SRC/zlib"
get "$NVHEADERS_URL" nv-codec-headers-$NVHEADERS_VERSION.tar.gz; unpack nv-codec-headers-$NVHEADERS_VERSION.tar.gz 1 "$SRC/nv-codec-headers"
get "$NASM_URL" nasm-$NASM_VERSION.tar.xz;             unpack nasm-$NASM_VERSION.tar.xz 1 "$SRC/nasm"
get "$LLVM_MINGW_URL" llvm-mingw-$LLVM_MINGW_VERSION.tar.xz; unpack llvm-mingw-$LLVM_MINGW_VERSION.tar.xz 1 "$TOOLS/llvm-mingw"
get "$ZIG_URL" zig-$ZIG_VERSION.tar.xz;                unpack zig-$ZIG_VERSION.tar.xz 1 "$TOOLS/zig"
get "$NDK_URL" android-ndk-$NDK_VERSION.zip
[ -d "$TOOLS/android-ndk-$NDK_VERSION" ] || unzip -q "$DL/android-ndk-$NDK_VERSION.zip" -d "$TOOLS"
if [ ! -x "$TOOLS/bin/nasm" ]; then (cd "$SRC/nasm" && ./configure --prefix="$TOOLS" >/dev/null && make -j8 nasm >/dev/null 2>&1 && mkdir -p "$TOOLS/bin" && cp nasm "$TOOLS/bin/"); fi
if [ ! -x "$TOOLS/venv/bin/meson" ]; then python3 -m venv "$TOOLS/venv" && "$TOOLS/venv/bin/pip" -q install meson==1.8.5; fi
echo "sources ready in $WORK"
