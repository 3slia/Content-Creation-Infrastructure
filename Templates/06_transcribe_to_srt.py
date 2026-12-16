# -*- coding: utf-8 -*-
"""
قالب 6: تفريغ صوت أو فيديو لملف ترجمة (.srt).

بيستخدم faster-whisper (مجاني، مفتوح المصدر) وبيشتغل على المعالج من غير
كارت شاشة.

التشغيل:
    python 06_transcribe_to_srt.py voice.mp3 --out subs.srt
    python 06_transcribe_to_srt.py video.mp4 --model small --language ar
    python 06_transcribe_to_srt.py voice.wav --out subs.srt --model small --language ar \
        --prompt "الدوري المصري: المقاولون العرب، مودرن سبورت، إنبي، طلائع الجيش"

نصيحة مهمة عن العربي: الموديلات الصغيرة بتغلط في أسماء الفرق والأعلام.
بتحسّن النتيجة بشكل واضح لو بعتّه --prompt فيه الأسماء المتوقعة في الكلام.

المتطلبات:
    pip install faster-whisper
"""

import argparse

from faster_whisper import WhisperModel


def format_timestamp(seconds: float) -> str:
    """بيحوّل الثواني لصيغة التوقيت اللي ملف الترجمة بيفهمها."""
    total_ms = int(round(seconds * 1000))
    hours, total_ms = divmod(total_ms, 3_600_000)
    minutes, total_ms = divmod(total_ms, 60_000)
    secs, ms = divmod(total_ms, 1000)
    return f"{hours:02d}:{minutes:02d}:{secs:02d},{ms:03d}"


def main() -> None:
    parser = argparse.ArgumentParser(description="تفريغ صوت لملف ترجمة srt")
    parser.add_argument("input", help="ملف الصوت أو الفيديو")
    parser.add_argument("--out", default="subs.srt", help="اسم ملف الترجمة الناتج")
    parser.add_argument(
        "--model",
        default="small",
        help="حجم الموديل: tiny أو base أو small أو medium أو large-v3. الأكبر أدق وأبطأ وأثقل في الرام",
    )
    parser.add_argument("--language", default=None, help="لغة الكلام، مثال: ar أو en. سيبها فاضية وهو هيكتشفها")
    parser.add_argument(
        "--prompt",
        default=None,
        help="جملة أو أسماء متوقعة في الكلام، بتساعد الموديل يكتب الأسماء صح (مهم جداً في العربي)",
    )
    args = parser.parse_args()

    print("بيحمّل الموديل... (أول مرة بس بياخد وقت)")
    model = WhisperModel(args.model, device="cpu", compute_type="int8")

    print("بيفرّغ...")
    segments, info = model.transcribe(
        args.input,
        language=args.language,
        vad_filter=True,
        initial_prompt=args.prompt,
    )

    with open(args.out, "w", encoding="utf-8") as f:
        for index, segment in enumerate(segments, start=1):
            start = format_timestamp(segment.start)
            end = format_timestamp(segment.end)
            text = segment.text.strip()
            f.write(f"{index}\n{start} --> {end}\n{text}\n\n")

    print(f"تم. الترجمة محفوظة في: {args.out}")
    if info.language_probability:
        print(f"اللغة المكتشفة: {info.language} (ثقة {info.language_probability:.0%})")


if __name__ == "__main__":
    main()
