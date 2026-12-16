#!/usr/bin/env bash
# قالب 5: تقطيع الصوت ولزق مقاطع ورا بعض.
#
# التقطيع:
#   bash 05_audio_cut_concat.sh cut voice.mp3 00:00:05 00:00:10 cut.mp3
#   (ياخد 10 ثواني تبدأ من الثانية 5)
#
# اللزق:
#   bash 05_audio_cut_concat.sh join joined.mp3 part1.mp3 part2.mp3 part3.mp3

set -euo pipefail

MODE="${1:-cut}"

case "$MODE" in
  cut)
    IN="${2:?محتاج ملف الصوت}"
    START="${3:-00:00:00}"
    DURATION="${4:-00:00:10}"
    OUT="${5:-cut.mp3}"
    ffmpeg -y -ss "$START" -t "$DURATION" -i "$IN" -c copy "$OUT"
    echo "تم التقطيع: $OUT"
    ;;
  join)
    OUT="${2:?محتاج اسم الملف الناتج}"
    shift 2
    if [ "$#" -lt 2 ]; then
      echo "محتاج مقطعين على الأقل." >&2
      exit 1
    fi
    LIST="$(mktemp)"
    for f in "$@"; do
      printf "file '%s'\n" "$(cd "$(dirname "$f")" && pwd)/$(basename "$f")" >> "$LIST"
    done
    ffmpeg -y -f concat -safe 0 -i "$LIST" -c copy "$OUT"
    rm -f "$LIST"
    echo "تم اللزق: $OUT"
    ;;
  *)
    echo "الاستخدام:" >&2
    echo "  $0 cut  voice.mp3 00:00:05 00:00:10 out.mp3" >&2
    echo "  $0 join out.mp3 a.mp3 b.mp3 c.mp3" >&2
    exit 1
    ;;
esac
