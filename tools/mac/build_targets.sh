#!/bin/bash
# Cross-builds the extension on a Mac:     bash tools/mac/build_targets.sh [android] [linux] [ios]
#  android: NDK r27c in ~/ffbuild/tools (tools/ffmpeg/fetch_sources.sh), or ANDROID_NDK_HOME
#  linux:   x86_64, glibc 2.28, with zig's clang from the same place (no Linux machine needed)
#  ios:     GMFFmpeg.xcframework (device + simulator), then FFmpeg.xcframework is zipped beside it
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; EXT="$ROOT/source/GMFFmpeg_gml/extensions/GMFFmpeg"; T="$HOME/ffbuild/tools"; LOG=/tmp/gmffmpeg_targets.log
export PATH="$HOME/tools/bin:$PATH"; cd "$EXT/source"; : > "$LOG"
run() { "$@" >> "$LOG" 2>&1 || { echo "FAILED: $*"; grep -E "error|undefined" "$LOG" | head -20; tail -5 "$LOG"; exit 1; }; }
for what in "${@:-android linux ios}"; do for t in $what; do
echo "== $t"
case $t in
android)
  export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$T/android-ndk-r27c}"; export ANDROID_NDK_ROOT="$ANDROID_NDK_HOME" ANDROID_NDK="$ANDROID_NDK_HOME" NDK_HOME="$ANDROID_NDK_HOME"
  for a in arm64-v8a armeabi-v7a x86_64; do run cmake --preset android-$a-release; run cmake --build --preset android-$a-release; done
  find "$EXT/AndroidSource" -name '*.so' -exec ls -la {} + | awk '{print $5, $9}' | sed "s#$EXT/##" ;;
linux)
  mkdir -p "$HOME/ffbuild/zigbin"
  printf '#!/bin/bash\nexec "%s/zig/zig" c++ -target x86_64-linux-gnu.2.28 "$@"\n' "$T" > "$HOME/ffbuild/zigbin/gm_cxx"
  printf '#!/bin/bash\nexec "%s/zig/zig" cc -target x86_64-linux-gnu.2.28 "$@"\n' "$T" > "$HOME/ffbuild/zigbin/gm_cc"
  chmod +x "$HOME/ffbuild/zigbin/"gm_c*
  run cmake -S . -B out/build/linux-zig -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=x86_64 "-DCMAKE_SHARED_LINKER_FLAGS=-s -Wl,--no-undefined" \
      -DCMAKE_C_COMPILER="$HOME/ffbuild/zigbin/gm_cc" -DCMAKE_CXX_COMPILER="$HOME/ffbuild/zigbin/gm_cxx"
  run cmake --build out/build/linux-zig

  SO=$(find out/build/linux-zig "$EXT" -maxdepth 2 -name 'libGMFFmpeg.so' | head -1); [ "$SO" -ef "$EXT/libGMFFmpeg.so" ] || cp "$SO" "$EXT/libGMFFmpeg.so"
  cp third_party/ffmpeg/lib/linux-x64/*.so.* "$EXT/"; ls -la "$EXT"/*.so* | awk '{print $5, $9}'; file "$EXT/libGMFFmpeg.so" ;;
ios)
  rm -rf out/_xcbuild_ios out/build/ios-xcframework-native-release
  run cmake --preset ios-xcframework-native-release
  run cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework
  mkdir -p "$EXT/iOSSourceFromMac"; rm -f "$EXT/iOSSourceFromMac/FFmpeg.zip"
  (cd third_party/ffmpeg/lib/ios && zip -q -r -y "$EXT/iOSSourceFromMac/FFmpeg.zip" FFmpeg.xcframework); ls -la "$EXT/iOSSourceFromMac" ;;
esac; done; done
grep -E "warning:" "$LOG" | grep -v "has no symbols" | sort -u | head -10 || true
