# -*- coding: utf-8 -*-
"""
قالب 1: تحويل نص لصوت بالعربي.

بيستخدم مكتبة edge-tts (مجانية، مفتوحة المصدر) اللي بتشغّل أصوات مايكروسوفت،
وفيها أصوات مصرية طبيعية.

التشغيل:
    python 01_text_to_speech.py --text "السلام عليكم" --out voice.mp3
    python 01_text_to_speech.py --file script.txt --voice ar-EG-SalmaNeural --out voice.mp3

المتطلبات:
    pip install edge-tts
"""
import argparse
import asyncio
import sys

import edge_tts

# الأصوات العربية. تقدر تشوف كل الأصوات المتاحة بالأمر: edge-tts --list-voices
VOICES = {
    "مصري رجل (شاكر)": "ar-EG-ShakirNeural",
    "مصري ست (سلمى)": "ar-EG-SalmaNeural",
    "سعودي رجل (حامد)": "ar-SA-HamedNeural",
    "سعودي ست (زارية)": "ar-SA-ZariyahNeural",
}


async def speak(text: str, voice: str, rate: str, out_path: str) -> None:
    """بيحوّل النص لصوت ويحفظه في الملف اللي انت اختارته."""
    communicate = edge_tts.Communicate(text, voice, rate=rate)
    await communicate.save(out_path)


def main() -> None:
    parser = argparse.ArgumentParser(description="تحويل نص لصوت بالعربي")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--text", help="النص اللي عايز تحوله لصوت")
    group.add_argument("--file", help="مسار ملف نصي فيه الكلام")
    parser.add_argument(
        "--voice",
        default="ar-EG-ShakirNeural",
        help="اسم الصوت، مثال: ar-EG-SalmaNeural. الأصوات المتاحة: "
        + ", ".join(f"{k} = {v}" for k, v in VOICES.items()),
    )
    parser.add_argument("--rate", default="+0%", help="سرعة الكلام: +10%% أسرع، -10%% أبطأ")
    parser.add_argument("--out", default="voice.mp3", help="اسم ملف الصوت الناتج")
    args = parser.parse_args()

    text = args.text or ""
    if args.file:
        with open(args.file, encoding="utf-8") as f:
            text = f.read()

    text = text.strip()
    if not text:
        sys.exit("مفيش نص. اكتب --text أو حط الكلام في ملف ومرّره بـ --file")

    asyncio.run(speak(text, args.voice, args.rate, args.out))
    print(f"تم. الصوت محفوظ في: {args.out}")


if __name__ == "__main__":
    main()
