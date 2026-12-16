#!/usr/bin/env bash
# قالب 2: صورة ثابتة + ملف صوت = فيديو.
#
# التشغيل:
#   bash 02_audio_to_video.sh image.jpg voice.mp3 video.mp4
#
# مدة الفيديو بتطلع قد مدة الصوت بالظبط.

set -euo pipefail

IMAGE="${1:-image.jpg}"
AUDIO="${2:-voice.mp3}"
OUT="${3:-video.mp4}"

for f in "$IMAGE" "$AUDIO"; do
  if [ ! -f "$f" ]; then
    echo "مش لاقي الملف: $f" >&2
    exit 1
  fi
done

ffmpeg -y -loop 1 -i "$IMAGE" -i "$AUDIO" \
  -c:v libx264 -tune stillimage -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 192k \
  -shortest "$OUT"

echo "تم. الفيديو: $OUT"
