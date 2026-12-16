# -*- coding: utf-8 -*-
"""
قالب 8: تعليق صوتي كامل من ملف سكريبت.

كل سطر في السكريبت بيتحول لمقطع صوت لوحده، وبعدين كل المقاطع بتتلزق في
ملف واحد. الفايدة: لو عايز تعدّل جملة، تعيد توليد المقطع بتاعها بس.

التشغيل:
    python 08_voiceover_from_script.py script.txt --out voiceover.mp3

المتطلبات:
    pip install edge-tts
    و FFmpeg متثبت على الجهاز.

طريقة كتابة السكريبت: جملة واحدة في كل سطر. السطور الفاضية بتتطنّش.
"""

import argparse
import asyncio
import os
import subprocess
import sys

import edge_tts


async def render_line(text: str, voice: str, rate: str, out_path: str) -> None:
    communicate = edge_tts.Communicate(text, voice, rate=rate)
    await communicate.save(out_path)


def main() -> None:
    parser = argparse.ArgumentParser(description="تعليق صوتي كامل من سكريبت")
    parser.add_argument("script", help="ملف السكريبت، جملة في كل سطر")
    parser.add_argument("--voice", default="ar-EG-ShakirNeural", help="اسم الصوت")
    parser.add_argument("--rate", default="+0%", help="سرعة الكلام")
    parser.add_argument("--out", default="voiceover.mp3", help="ملف الصوت النهائي")
    parser.add_argument("--parts-dir", default="parts", help="مجلد المقاطع المؤقتة")
    args = parser.parse_args()

    with open(args.script, encoding="utf-8") as f:
        lines = [line.strip() for line in f if line.strip()]

    if not lines:
        sys.exit("الملف فاضي. اكتب جملة في كل سطر.")

    os.makedirs(args.parts_dir, exist_ok=True)

    part_paths = []
    for index, line in enumerate(lines, start=1):
        part_path = os.path.join(args.parts_dir, f"part_{index:03d}.mp3")
        print(f"[{index}/{len(lines)}] {line[:40]}...")
        asyncio.run(render_line(line, args.voice, args.rate, part_path))
        part_paths.append(part_path)

    list_path = os.path.join(args.parts_dir, "list.txt")
    with open(list_path, "w", encoding="utf-8") as f:
        for path in part_paths:
            f.write(f"file '{os.path.abspath(path)}'\n")

    subprocess.run(
        ["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", list_path, "-c", "copy", args.out],
        check=True,
    )

    print(f"تم. التعليق الصوتي: {args.out} ({len(part_paths)} مقطع)")


if __name__ == "__main__":
    main()
