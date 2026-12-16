#!/usr/bin/env bash
# قالب 7: تحويل نص لصوت من غير إنترنت بـ Piper.
#
# التشغيل:
#   bash 07_piper_offline_tts.sh ar_JO-kareem-medium.onnx script.txt voice.wav
#
# محتاج حاجتين قبل ما تشغله:
#   1) تثبيت piper:  pip install piper-tts
#   2) تنزيل ملف الموديل (.onnx) وملفه (.onnx.json) من مستودع أصوات Piper
#      على Hugging Face، وتحطهم في نفس المجلد.

set -euo pipefail

MODEL="${1:?محتاج مسار ملف الموديل .onnx}"
TEXT_FILE="${2:?محتاج ملف النص}"
OUT="${3:-voice.wav}"

if [ ! -f "$MODEL" ]; then
  echo "مش لاقي الموديل: $MODEL" >&2
  exit 1
fi
if [ ! -f "$TEXT_FILE" ]; then
  echo "مش لاقي ملف النص: $TEXT_FILE" >&2
  exit 1
fi

piper --model "$MODEL" --output_file "$OUT" < "$TEXT_FILE"

echo "تم. الصوت: $OUT"
