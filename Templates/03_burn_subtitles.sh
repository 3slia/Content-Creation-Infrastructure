#!/usr/bin/env bash
# قالب 3: حرق الترجمة على الفيديو.
#
# التشغيل:
#   bash 03_burn_subtitles.sh video.mp4 subs.srt video_subbed.mp4
#   FONT="Noto Naskh Arabic" bash 03_burn_subtitles.sh video.mp4 subs.srt out.mp4
#
# "حرق" يعني الترجمة تبقى جزء من الصورة، فبتظهر في أي مشغل وأي موبايل.
# لو العربي طالع مربعات، غيّر الخط لواحد عربي متثبت على جهازك.

set -euo pipefail

VIDEO="${1:-video.mp4}"
SUBS="${2:-subs.srt}"
OUT="${3:-video_subbed.mp4}"
FONT="${FONT:-Arial}"
FONTSIZE="${FONTSIZE:-24}"

if [ ! -f "$VIDEO" ] || [ ! -f "$SUBS" ]; then
  echo "مش لاقي الفيديو أو ملف الترجمة. اتأكد من المسارات." >&2
  exit 1
fi

ffmpeg -y -i "$VIDEO" \
  -vf "subtitles=${SUBS}:force_style='FontName=${FONT},FontSize=${FONTSIZE},PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,BorderStyle=1,Outline=2,Shadow=0,Alignment=2,MarginV=40'" \
  -c:a copy "$OUT"

echo "تم. الفيديو بالترجمة: $OUT"
