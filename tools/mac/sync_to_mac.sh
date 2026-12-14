#!/bin/bash
# Copies the repo to the Mac (ssh alias macmini) as ~/Github/GMFFmpeg. Build trees on the Mac are kept.
#     bash tools/mac/sync_to_mac.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
tar cf - --exclude=.git --exclude='*/source/out' --exclude='./build' --exclude='*/third_party/ffmpeg' --exclude='*.dylib' --exclude='*.dll' --exclude='*.so' --exclude='*.so.*' --exclude='*.zip' . | ssh -o BatchMode=yes macmini 'mkdir -p ~/Github/GMFFmpeg && cd ~/Github/GMFFmpeg && tar xf - && echo synced to mac' 2>&1 | grep -v -i -E 'post-quantum|store now|upgraded'
