#!/usr/bin/env bash
# قالب 5: تقطيع الصوت ولزق مقاطع ورا بعض.
#
# التقطيع:
#   bash 05_audio_cut_concat.sh cut voice.mp3 00:00:05 00:00:10 cut.mp3
#   (ياخد 10 ثواني تبدأ من الثانية 5)
#
# اللزق:
#   bash 05_audio_cut_concat.sh join joined.mp3 part1.mp3 part2.mp3 part3.mp3
#   bash 05_audio_cut_concat.sh join video.mp4 scene1.mp4 scene2.mp4 --audio voice_full.wav
#
# --audio: بيتحط بعد المقاطع، وبيلزق الصوت الأصلي الكامل على الفيديو بعد اللزق.
# ده الوضع الصح لما تكون المقاطع كلها متقطعة من نفس ملف الصوت.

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

    MASTER_AUDIO=""
    FILES=()
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --audio) MASTER_AUDIO="${2:?--audio محتاج مسار ملف}"; shift 2 ;;
        *) FILES+=("$1"); shift ;;
      esac
    done

    if [ "${#FILES[@]}" -lt 2 ]; then
      echo "محتاج مقطعين على الأقل." >&2
      exit 1
    fi

    LIST="$(mktemp)"
    for f in "${FILES[@]}"; do
      printf "file '%s'\n" "$(cd "$(dirname "$f")" && pwd)/$(basename "$f")" >> "$LIST"
    done

    # ملاحظة عن الصوت (اتظبطت بعد تجربة حقيقية):
    # اللزق بـ -c copy لوحده بيخلّي الصوت يتزح عن الصورة. في فيديو 38 ثانية
    # اتجمّع من 7 مشاهد، الصوت كان متأخر بحوالي 0.4 ثانية، لأن كل مقطع
    # AAC بيجيب معاه تأخير الترميز بتاعه (priming) والـ timestamps بتتجمّع غلط.
    # وكمان أي مقطع فيديو مدته بتتقص لأقرب فريم كامل، فالصوت بيتجمّع أطول
    # من الصورة شوية مع كل مقطع.
    # الحل على مرحلتين:
    #   1) لو معاك ملف الصوت الأصلي الكامل (--audio)، الفيديو يتلزق بـ -c copy
    #      والصوت الأصلي بيتحط فوقه زي ما هو. ده الوضع المظبوط بالمللي.
    #   2) لو مفيش ملف صوت أصلي، بنعيد بناء الصوت من المقاطع نفسها بفك
    #      ترميز وترميز مرة واحدة، وبنحذّر إن ممكن يفضل فرق بسيط.
    if ffprobe -v error -select_streams v:0 -show_entries stream=index -of csv=p=0 "${FILES[0]}" | grep -q .; then
      VTMP="$(mktemp --suffix=.mkv)"
      ffmpeg -y -v error -f concat -safe 0 -i "$LIST" -map 0:v:0 -c copy -an "$VTMP"
      if [ -n "$MASTER_AUDIO" ]; then
        ffmpeg -y -v error -i "$VTMP" -i "$MASTER_AUDIO" \
          -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 192k "$OUT"
      else
        ATMP="$(mktemp --suffix=.m4a)"
        ARGS=(); FILTER=""
        i=0
        for f in "${FILES[@]}"; do
          ARGS+=(-i "$f")
          FILTER="${FILTER}[$i:a]"
          i=$((i + 1))
        done
        ffmpeg -y -v error "${ARGS[@]}" \
          -filter_complex "${FILTER}concat=n=$i:v=0:a=1[outa]" \
          -map "[outa]" -c:a aac -b:a 192k "$ATMP"
        ffmpeg -y -v error -i "$VTMP" -i "$ATMP" \
          -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 192k "$OUT"
        rm -f "$ATMP"
        echo "تحذير: مفيش --audio، فالصوت اتبني من المقاطع. ممكن يفضل فرق بسيط عن الصورة." >&2
      fi
      rm -f "$VTMP"
    else
      # صوت بس: wav و flac بيتنسخوا من غير خسارة، غير كده بنعيد الترميز
      # عشان مفيش فراغات أو إزاحة بين المقاطع.
      case "${OUT##*.}" in
        wav|WAV)          ffmpeg -y -v error -f concat -safe 0 -i "$LIST" -vn -c:a pcm_s16le "$OUT" ;;
        flac|FLAC)        ffmpeg -y -v error -f concat -safe 0 -i "$LIST" -vn -c:a flac "$OUT" ;;
        m4a|M4A|aac|AAC)  ffmpeg -y -v error -f concat -safe 0 -i "$LIST" -vn -c:a aac -b:a 192k "$OUT" ;;
        *)                ffmpeg -y -v error -f concat -safe 0 -i "$LIST" -vn -c:a libmp3lame -q:a 2 "$OUT" ;;
      esac
    fi

    rm -f "$LIST"
    echo "تم اللزق: $OUT"
    ;;
  *)
    echo "الاستخدام:" >&2
    echo "  $0 cut  voice.mp3 00:00:05 00:00:10 out.mp3" >&2
    echo "  $0 join out.mp3 a.mp3 b.mp3 c.mp3" >&2
    echo "  $0 join out.mp4 scene1.mp4 scene2.mp4 --audio voice_full.wav" >&2
    exit 1
    ;;
esac
