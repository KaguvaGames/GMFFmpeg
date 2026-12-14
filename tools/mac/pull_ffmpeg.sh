#!/bin/bash
# Copies the FFmpeg libraries built on the Mac (tools/ffmpeg/build.sh) into this repo. Resumes when the network breaks.
#     bash tools/mac/pull_ffmpeg.sh
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
D="$ROOT/source/GMFFmpeg_gml/extensions/GMFFmpeg/source/third_party"
T="$ROOT/build"; mkdir -p "$T"; cd "$T" || exit 1
rm -f ffmpeg_libs.tgz
SUM=""
for i in 1 2 3 4 5; do
  SUM=$(ssh -n -o BatchMode=yes -o ConnectTimeout=20 macmini 'cd ~/Github/GMFFmpeg/source/GMFFmpeg_gml/extensions/GMFFmpeg/source/third_party && tar czf ~/ffbuild/ffmpeg_libs.tgz ffmpeg && shasum -a 256 ~/ffbuild/ffmpeg_libs.tgz' 2>/dev/null | cut -d' ' -f1)
  [ -n "$SUM" ] && break
done
[ -n "$SUM" ] || { echo "the Mac does not answer"; exit 1; }
for i in $(seq 1 30); do
  echo "reget ffbuild/ffmpeg_libs.tgz ffmpeg_libs.tgz" | sftp -q -o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=5 -b - macmini > /dev/null 2>&1
  [ "$(sha256sum ffmpeg_libs.tgz 2>/dev/null | cut -d' ' -f1)" = "$SUM" ] && break
done
[ "$(sha256sum ffmpeg_libs.tgz | cut -d' ' -f1)" = "$SUM" ] || { echo "the copy did not finish"; exit 1; }
rm -rf "$D/ffmpeg"; tar xzf ffmpeg_libs.tgz -C "$D" && rm -f ffmpeg_libs.tgz
du -sh "$D"/ffmpeg/lib/*
