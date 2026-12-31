#!/bin/bash
# Builds FFmpeg (LGPL 2.1+, unmodified source) with libvpx, libopus and dav1d (BSD) inside, for one platform.
#     bash tools/ffmpeg/build.sh macos | windows-x64 | linux-x64 | android-arm64-v8a | android-armeabi-v7a | android-x86_64 | ios
# Every platform is built on a Mac (Apple clang, llvm-mingw, zig, the Android NDK): run fetch_sources.sh first.
# Output: extensions/GMFFmpeg/source/third_party/ffmpeg/{include,lib/<platform>}. FFmpeg stays in shared libraries of its own,
# with their upstream names, so anyone can replace them (that is what the LGPL asks for).
set -euo pipefail
PLAT="${1:?platform}"
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
. "$HERE/versions.sh"; . "$HERE/configure_flags.sh"
WORK="${GMFF_WORK:-$HOME/ffbuild}"; SRC="$WORK/src"; TOOLS="$WORK/tools"
OUT="$ROOT/source/GMFFmpeg_gml/extensions/GMFFmpeg/source/third_party/ffmpeg"
export PATH="$TOOLS/bin:$TOOLS/venv/bin:$HOME/tools/bin:$PATH"
# libvpx's configure looks for readelf, which a Mac does not have
mkdir -p "$WORK/elfbin"; ln -sf "$TOOLS/llvm-mingw/bin/llvm-readelf" "$WORK/elfbin/readelf"; export PATH="$WORK/elfbin:$PATH"
J="-j$(sysctl -n hw.ncpu)"
LOG="$WORK/log"; mkdir -p "$LOG"
run() { local l="$LOG/$SLICE-$1.log"; shift; "$@" > "$l" 2>&1 || { echo "FAILED: $* (see $l)"; grep -iE "error|not found|unable" "$l" | head -15; tail -8 "$l"; exit 1; }; }

# ---------------------------------------------------------------------------------------------------------------------
# One architecture. Expects: SLICE CC CXX AR RANLIB STRIP NM CFLAGS_X LDFLAGS_X FF_ARCH FF_OS HOST(autoconf) VPX_TARGET MESON_SYS MESON_CPU LINKING(shared|static)
# ---------------------------------------------------------------------------------------------------------------------
slice() {
  B="$WORK/build/$SLICE"; P="$B/prefix"; mkdir -p "$B" "$P/lib/pkgconfig"
  echo "== $SLICE"
  export PKG_CONFIG_LIBDIR="$P/lib/pkgconfig" PKG_CONFIG_PATH=
  # A pkg-config that only has to read our own .pc files (none is installed on a plain Mac)
  mkdir -p "$B/bin"; cp "$HERE/mini_pkg_config.py" "$B/bin/pkg-config"; chmod +x "$B/bin/pkg-config"; export PATH="$B/bin:$PATH"

  if [ ! -f "$P/lib/libopus.a" ]; then
    rm -rf "$B/opus"; mkdir "$B/opus"; pushd "$B/opus" >/dev/null
    CC="$CC" AR="$AR" RANLIB="$RANLIB" NM="$NM" CFLAGS="-O2 -fPIC -ffile-prefix-map=$SRC=src $CFLAGS_X" LDFLAGS="$LDFLAGS_X" run opus-conf "$SRC/opus/configure" --host="$HOST" --prefix="$P" --disable-shared --enable-static --disable-doc --disable-extra-programs ${OPUS_X:-}
    run opus make $J install; popd >/dev/null
  fi
  if [ ! -f "$P/lib/libvpx.a" ]; then
    rm -rf "$B/vpx"; mkdir "$B/vpx"; pushd "$B/vpx" >/dev/null
    CC="$CC" CXX="$CXX" LD="$CC" AR="$AR" STRIP="$STRIP" NM="$NM" AS="${VPX_AS:-}" run vpx-conf "$SRC/libvpx/configure" --target="$VPX_TARGET" --prefix="$P" --disable-examples --disable-tools --disable-docs --disable-unit-tests --enable-pic \
      --enable-runtime-cpu-detect --enable-vp8 --enable-vp9 --enable-vp9-highbitdepth --disable-webm-io --disable-libyuv --extra-cflags="$CFLAGS_X" --extra-cxxflags="$CFLAGS_X" ${VPX_X:-}
    if [ -n "${VPX_SIM:-}" ]; then sed -i '' -E 's/-mi(phone)?os-version-min=[0-9.]+/-mios-simulator-version-min=14.0/g; s#iPhoneOS#iPhoneSimulator#g' ./*.mk; fi   # configure only knows real devices
    run vpx make $J install; popd >/dev/null
  fi
  if [ ! -f "$P/lib/libdav1d.a" ]; then
    rm -rf "$B/dav1d"
    q() { local s=""; for w in $1; do s="$s'$w',"; done; echo "[${s%,}]"; }
    cat > "$B/cross.txt" <<M
[binaries]
c = $(q "$CC")
ar = $(q "$AR")
strip = $(q "$STRIP")
nasm = '$TOOLS/bin/nasm'
[built-in options]
c_args = $(q "$CFLAGS_X")
c_link_args = $(q "$CFLAGS_X $LDFLAGS_X")
[properties]
needs_exe_wrapper = true
[host_machine]
system = '$MESON_SYS'
cpu_family = '$MESON_CPU'
cpu = '$MESON_CPU'
endian = 'little'
M
    run dav1d-conf meson setup "$B/dav1d" "$SRC/dav1d" --cross-file "$B/cross.txt" --prefix "$P" --libdir lib --default-library static --buildtype release -Denable_tools=false -Denable_tests=false -Dlogging=false ${DAV1D_X:-}
    run dav1d ninja -C "$B/dav1d" install
  fi
  if [ -n "${NEED_ZLIB:-}" ] && [ ! -f "$P/lib/libz.a" ]; then
    rm -rf "$B/zlib"; cp -R "$SRC/zlib" "$B/zlib"; pushd "$B/zlib" >/dev/null
    for f in adler32 crc32 deflate inflate inftrees inffast trees zutil compress uncompr infback; do run "zlib-$f" $CC $CFLAGS_X -O2 -fPIC -DHAVE_UNISTD_H -c $f.c -o $f.o; done
    $AR rcs "$P/lib/libz.a" *.o; $RANLIB "$P/lib/libz.a"; mkdir -p "$P/include"; cp zlib.h zconf.h "$P/include/"; popd >/dev/null
  fi
  if [ -n "${NEED_NV:-}" ] && [ ! -f "$P/lib/pkgconfig/ffnvcodec.pc" ]; then run nv make -C "$SRC/nv-codec-headers" PREFIX="$P" install; fi

  if [ ! -f "$B/ffmpeg/.done" ]; then
    rm -rf "$B/ffmpeg"; mkdir "$B/ffmpeg"; pushd "$B/ffmpeg" >/dev/null
    local link="--enable-shared --disable-static"; [ "$LINKING" = static ] && link="--enable-static --disable-shared"
    # shellcheck disable=SC2046
    run ffmpeg-conf "$SRC/ffmpeg/configure" --prefix="$P" --enable-cross-compile --target-os="$FF_OS" --arch="$FF_ARCH" --cc="$CC" --cxx="$CXX" --ar="$AR" --ranlib="$RANLIB" --nm="$NM" --strip="$STRIP" \
      --pkg-config="$B/bin/pkg-config" --extra-cflags="-I$P/include $CFLAGS_X" --extra-ldflags="-L$P/lib $LDFLAGS_X" $link $(common_flags) \
      --enable-decoder=$DECODERS${DEC_X:-} --enable-encoder=$ENCODERS${ENC_X:-} --enable-protocol=$PROTOCOLS${PROTO_X:-} "${FF_X[@]}"
    # zig's headers come from a newer glibc than the one we build for: sys/sysctl.h is gone there
    if [ "$FF_OS" = linux ]; then sed -i '' 's/#define HAVE_SYSCTL 1/#define HAVE_SYSCTL 0/' config.h; fi
    grep -E "^License:" "$LOG/$SLICE-ffmpeg-conf.log"
    grep -q "^License: LGPL version 2.1 or later" "$LOG/$SLICE-ffmpeg-conf.log" || { echo "NOT AN LGPL 2.1 BUILD"; exit 1; }
    run ffmpeg make $J; run ffmpeg-install make install; touch .done; popd >/dev/null
  fi
}
headers() { mkdir -p "$OUT/include"; rm -rf "$OUT/include"/lib*; for l in avcodec avfilter avformat avutil swresample swscale; do cp -R "$P/include/lib$l" "$OUT/include/"; done; cp "$SRC/ffmpeg/COPYING.LGPLv2.1" "$OUT/"; }
LIBS="avutil swresample swscale avcodec avformat avfilter"

apple() { # sdk arch minflag
  local sdk; sdk=$(xcrun --sdk "$1" --show-sdk-path)
  CC="$(xcrun --sdk "$1" -f clang) -arch $2 -isysroot $sdk $3"; CXX="$(xcrun --sdk "$1" -f clang++) -arch $2 -isysroot $sdk $3"
  AR="$(xcrun -f ar)"; RANLIB="$(xcrun -f ranlib)"; STRIP="$(xcrun -f strip)"; NM="$(xcrun -f nm)"; CFLAGS_X=""; LDFLAGS_X=""
  MESON_SYS=darwin; FF_OS=darwin
  if [ "$2" = arm64 ]; then HOST=aarch64-apple-darwin; FF_ARCH=aarch64; MESON_CPU=aarch64; else HOST=x86_64-apple-darwin; FF_ARCH=x86_64; MESON_CPU=x86_64; fi
  FF_X=(--enable-videotoolbox --enable-securetransport --enable-hwaccel=h264_videotoolbox,hevc_videotoolbox,vp9_videotoolbox,mpeg4_videotoolbox,prores_videotoolbox --x86asmexe="$TOOLS/bin/nasm")
  ENC_X=,h264_videotoolbox,hevc_videotoolbox; PROTO_X=,https,tls_securetransport,tls
}

case "$PLAT" in
macos)
  LINKING=shared
  for a in arm64 x86_64; do
    SLICE=macos-$a; apple macosx $a -mmacosx-version-min=11.0; VPX_TARGET=$a-darwin20-gcc
    FF_X+=(--install-name-dir=@rpath); slice
  done
  D="$OUT/lib/macos"; rm -rf "$D"; mkdir -p "$D"
  for l in $LIBS; do
    f=$(basename "$(ls "$WORK/build/macos-arm64/prefix/lib/lib$l".[0-9]*.dylib | awk '{print length, $0}' | sort -n | head -1 | cut -d' ' -f2)")   # libavcodec.62.dylib
    lipo -create "$WORK/build/macos-arm64/prefix/lib/$f" "$WORK/build/macos-x86_64/prefix/lib/$f" -output "$D/$f"
    strip -x "$D/$f" 2>/dev/null || true; install_name_tool -add_rpath @loader_path "$D/$f" 2>/dev/null || true; codesign --force --sign - "$D/$f" 2>/dev/null
  done
  headers; otool -L "$D"/libavcodec*.dylib | head -20;;
windows-x64)
  LINKING=shared; SLICE=windows-x64; T="$TOOLS/llvm-mingw/bin"; X=x86_64-w64-mingw32
  CC="$T/$X-clang"; CXX="$T/$X-clang++"; AR="$T/llvm-ar"; RANLIB="$T/llvm-ranlib"; STRIP="$T/llvm-strip"; NM="$T/llvm-nm"; export RC="$T/$X-windres"
  CFLAGS_X="-D_WIN32_WINNT=0x0A00"; LDFLAGS_X="-s"; HOST=$X; FF_ARCH=x86_64; FF_OS=mingw32; MESON_SYS=windows; MESON_CPU=x86_64; VPX_TARGET=x86_64-win64-gcc; NEED_ZLIB=1; NEED_NV=1
  OPUS_X="--disable-stack-protector"
  FF_X=(--enable-w32threads --disable-pthreads --windres="$T/$X-windres" --x86asmexe="$TOOLS/bin/nasm" --enable-mediafoundation --enable-d3d11va --enable-schannel --enable-ffnvcodec --enable-nvenc
        --enable-hwaccel=h264_d3d11va,h264_d3d11va2,hevc_d3d11va,hevc_d3d11va2,vp9_d3d11va,vp9_d3d11va2)
  ENC_X=,h264_mf,hevc_mf,av1_mf,h264_nvenc,hevc_nvenc,av1_nvenc; PROTO_X=,https,tls_schannel,tls
  mkdir -p "$WORK/mingwbin"; ln -sf "$T/$X-dlltool" "$WORK/mingwbin/dlltool"; export PATH="$WORK/mingwbin:$PATH"
  for l in pthread winpthread; do rm -f "$TOOLS/llvm-mingw/$X/lib/lib$l.dll.a"; done   # winpthread goes inside: one DLL less to ship
  slice
  D="$OUT/lib/windows-x64"; rm -rf "$D"; mkdir -p "$D"
  for l in $LIBS; do cp "$P/bin/$l"-[0-9]*.dll "$D/"; cp "$P/lib/lib$l.dll.a" "$D/$l.lib"; done
  headers; for f in "$D"/*.dll; do echo "$(basename "$f"): $("$T/llvm-objdump" -p "$f" | grep "DLL Name" | sed 's/.*: //' | tr '\n' ' ')"; done;;
linux-x64)
  LINKING=shared; SLICE=linux-x64; ZT="x86_64-linux-gnu.2.28"; mkdir -p "$WORK/zigbin"; Z="$TOOLS/zig/zig"
  for t in cc c++ ar ranlib; do a=""; case $t in cc|c++) a="-target $ZT -fno-sanitize=undefined";; esac; printf '#!/bin/bash\nexec "%s" %s %s "$@"\n' "$Z" "$t" "$a" > "$WORK/zigbin/z$t"; chmod +x "$WORK/zigbin/z$t"; done
  # The libraries find each other in their own folder (written here: configure, make and sh each want another number of $)
  printf '#!/bin/bash\ncase " $* " in *" -shared "*) set -- "$@" "-Wl,-rpath,\\$ORIGIN";; esac\nexec "%s" cc -target %s -fno-sanitize=undefined "$@"\n' "$Z" "$ZT" > "$WORK/zigbin/zcc"
  CC="$WORK/zigbin/zcc"; CXX="$WORK/zigbin/zc++"; AR="$WORK/zigbin/zar"; RANLIB="$WORK/zigbin/zranlib"; STRIP="$TOOLS/llvm-mingw/bin/llvm-strip"; NM="$TOOLS/llvm-mingw/bin/llvm-nm"
  CFLAGS_X=""; LDFLAGS_X=""; HOST=x86_64-linux-gnu; FF_ARCH=x86_64; FF_OS=linux; MESON_SYS=linux; MESON_CPU=x86_64; VPX_TARGET=x86_64-linux-gcc; NEED_ZLIB=1; NEED_NV=1
  FF_X=(--x86asmexe="$TOOLS/bin/nasm" --enable-ffnvcodec --enable-nvenc --enable-nvdec --enable-hwaccel=h264_nvdec,hevc_nvdec,vp9_nvdec,vp8_nvdec)
  ENC_X=,h264_nvenc,hevc_nvenc,av1_nvenc; slice
  D="$OUT/lib/linux-x64"; rm -rf "$D"; mkdir -p "$D"
  for l in $LIBS; do s=$("$TOOLS/llvm-mingw/bin/llvm-readelf" -d "$P/lib/lib$l.so" | sed -n 's/.*SONAME.*\[\(.*\)\].*/\1/p'); cp -L "$P/lib/lib$l.so" "$D/$s"; "$STRIP" --strip-unneeded "$D/$s"; done
  headers; "$TOOLS/llvm-mingw/bin/llvm-readelf" -d "$D"/libavcodec.so.* | grep -E "NEEDED|SONAME|PATH";;
android-*)
  ABI="${PLAT#android-}"; LINKING=shared; SLICE=$PLAT; N="$TOOLS/android-ndk-$NDK_VERSION/toolchains/llvm/prebuilt/darwin-x86_64/bin"
  AR="$N/llvm-ar"; RANLIB="$N/llvm-ranlib"; STRIP="$N/llvm-strip"; NM="$N/llvm-nm"; CFLAGS_X=""; LDFLAGS_X="-Wl,-z,max-page-size=16384"; FF_OS=android; MESON_SYS=android
  case "$ABI" in
    arm64-v8a) T=aarch64-linux-android; FF_ARCH=aarch64; MESON_CPU=aarch64; VPX_TARGET=arm64-android-gcc; FF_X=();;
    armeabi-v7a) T=armv7a-linux-androideabi; FF_ARCH=arm; MESON_CPU=arm; VPX_TARGET=armv7-android-gcc; VPX_X="--enable-neon --disable-neon-asm"; CFLAGS_X="-mfpu=neon -mthumb"; FF_X=(--cpu=armv7-a --enable-neon);;
    x86_64) T=x86_64-linux-android; FF_ARCH=x86_64; MESON_CPU=x86_64; VPX_TARGET=x86_64-android-gcc; FF_X=(--x86asmexe="$TOOLS/bin/nasm");;
  esac
  CC="$N/${T}21-clang"; CXX="$N/${T}21-clang++"; HOST=$T
  FF_X+=(--enable-jni --enable-mediacodec)
  DEC_X=,h264_mediacodec,hevc_mediacodec,vp8_mediacodec,vp9_mediacodec,av1_mediacodec,mpeg4_mediacodec; ENC_X=,h264_mediacodec,hevc_mediacodec,av1_mediacodec
  slice
  D="$OUT/lib/$PLAT"; rm -rf "$D"; mkdir -p "$D"
  for l in $LIBS; do cp -L "$P/lib/lib$l.so" "$D/"; "$STRIP" --strip-unneeded "$D/lib$l.so"; done
  headers; "$N/llvm-readelf" -lW "$D/libavcodec.so" | grep LOAD | head -2; "$N/llvm-readelf" -d "$D/libavcodec.so" | grep -E "NEEDED|SONAME";;
ios)
  # iOS apps embed dynamic code as frameworks: FFmpeg's five libraries go into one, FFmpeg.framework
  LINKING=static; fw() { # dest archs...
    local d="$1" plat="$2"; shift 2; rm -rf "$d"; mkdir -p "$d/Headers"; local parts=()
    for a in "$@"; do local b="$WORK/build/$a/prefix/lib"
      local ccx; ccx=$(cat "$WORK/build/$a/cc"); local all=(); for l in $LIBS; do all+=(-Wl,-force_load,"$b/lib$l.a"); done
      $ccx -dynamiclib -o "$WORK/build/$a/FFmpeg.dylib" "${all[@]}" "$b/libvpx.a" "$b/libopus.a" "$b/libdav1d.a" -lz -lm -install_name @rpath/FFmpeg.framework/FFmpeg -Wl,-dead_strip \
        -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework CoreFoundation -framework Security -framework Foundation
      parts+=("$WORK/build/$a/FFmpeg.dylib"); done
    lipo -create "${parts[@]}" -output "$d/FFmpeg"; strip -x "$d/FFmpeg" 2>/dev/null || true
    cp -R "$OUT/include/." "$d/Headers/"
    cat > "$d/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>FFmpeg</string>
  <key>CFBundleIdentifier</key><string>org.ffmpeg.FFmpeg</string>
  <key>CFBundleName</key><string>FFmpeg</string>
  <key>CFBundlePackageType</key><string>FMWK</string>
  <key>CFBundleShortVersionString</key><string>$FFMPEG_VERSION</string>
  <key>CFBundleVersion</key><string>$FFMPEG_VERSION</string>
  <key>CFBundleSupportedPlatforms</key><array><string>$plat</string></array>
  <key>MinimumOSVersion</key><string>13.0</string>
</dict></plist>
PL
    codesign --force --sign - "$d" 2>/dev/null || true; }
  SLICE=ios-arm64; apple iphoneos arm64 -miphoneos-version-min=13.0; VPX_TARGET=arm64-darwin-gcc; slice; echo "$CC" > "$B/cc"; headers
  VPX_SIM=1; SLICE=ios-sim-arm64; apple iphonesimulator arm64 -mios-simulator-version-min=14.0; VPX_TARGET=arm64-darwin-gcc; slice; echo "$CC" > "$B/cc"
  D="$OUT/lib/ios"; rm -rf "$D"; mkdir -p "$D"
  fw "$WORK/build/fw-dev/FFmpeg.framework" iPhoneOS ios-arm64; fw "$WORK/build/fw-sim/FFmpeg.framework" iPhoneSimulator ios-sim-arm64
  xcodebuild -create-xcframework -framework "$WORK/build/fw-dev/FFmpeg.framework" -framework "$WORK/build/fw-sim/FFmpeg.framework" -output "$D/FFmpeg.xcframework";;
*) echo "unknown platform $PLAT"; exit 2;;
esac
cp "$SRC/libvpx/LICENSE" "$OUT/LICENSE.libvpx"; cp "$SRC/opus/COPYING" "$OUT/LICENSE.opus"; cp "$SRC/dav1d/COPYING" "$OUT/LICENSE.dav1d"; cp "$SRC/zlib/LICENSE" "$OUT/LICENSE.zlib" 2>/dev/null || true
du -sh "$D"; ls -l "$D"
