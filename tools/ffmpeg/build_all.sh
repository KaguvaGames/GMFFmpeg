#!/bin/bash
# Every platform, one after the other (about 40 minutes on an M1). Stops at the first failure of each, goes on with the next.
HERE="$(cd "$(dirname "$0")" && pwd)"
for p in ${@:-macos windows-x64 linux-x64 android-arm64-v8a android-armeabi-v7a android-x86_64 ios}; do echo "#### $p $(date +%H:%M)"; bash "$HERE/build.sh" "$p" || echo "#### $p FAILED"; done
echo "#### all done $(date +%H:%M)"
