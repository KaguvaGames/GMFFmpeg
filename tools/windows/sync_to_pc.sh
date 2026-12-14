#!/bin/bash
# Copies the repo to the Windows PC (ssh alias windowspc) as C:\Github\GMFFmpeg, without .git, build trees and binaries.
#     bash tools/windows/sync_to_pc.sh          sources only
#     bash tools/windows/sync_to_pc.sh --all    with FFmpeg's Windows libraries and headers
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; E=source/GMFFmpeg_gml/extensions/GMFFmpeg
cd "$ROOT"; mkdir -p build
X=(--exclude=.git --exclude=./build --exclude="./$E/source/out" --exclude='*/ffmpeg/lib/macos' --exclude='*/ffmpeg/lib/ios' --exclude='*/ffmpeg/lib/linux-x64'
   --exclude='*/ffmpeg/lib/android-*' --exclude='*.dylib' --exclude='*.so' --exclude='*.so.*' --exclude='*.zip' --exclude='*.aar')
[ "${1:-}" = --all ] || X+=(--exclude='*/third_party/ffmpeg' --exclude='*.dll')
tar czf build/to_pc.tgz "${X[@]}" .
quiet() { grep -v -i -E 'post-quantum|store now|upgraded' || true; }
ssh -n -o BatchMode=yes windowspc 'if not exist C:\gmx\gmffmpeg mkdir C:\gmx\gmffmpeg & if not exist C:\Github\GMFFmpeg mkdir C:\Github\GMFFmpeg' 2>&1 | quiet
scp -q -o BatchMode=yes build/to_pc.tgz windowspc:C:/gmx/gmffmpeg/to_pc.tgz 2>&1 | quiet
ssh -n -o BatchMode=yes windowspc 'cd /d C:\Github\GMFFmpeg && tar xzf C:\gmx\gmffmpeg\to_pc.tgz && echo synced to windows' 2>&1 | quiet
