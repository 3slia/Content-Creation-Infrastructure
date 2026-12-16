#!/usr/bin/env bash
# قالب 4: سلسلة صور (فريمات) = فيديو.
#
# التشغيل:
#   bash 04_frames_to_video.sh frames 30 video.mp4
#
# الصور لازم تكون بأسماء مرتبة: frame_0001.png, frame_0002.png, ...
# الرقم التاني هو عدد الفريمات في الثانية (FPS). 30 مناسب لمعظم الشغل.

set -euo pipefail

DIR="${1:-frames}"
FPS="${2:-30}"
OUT="${3:-video.mp4}"

if [ ! -d "$DIR" ]; then
  echo "مش لاقي مجلد الصور: $DIR" >&2
  exit 1
fi

ffmpeg -y -framerate "$FPS" -i "$DIR/frame_%04d.png" \
  -c:v libx264 -pix_fmt yuv420p "$OUT"

echo "تم. الفيديو: $OUT"
