# القوالب الجاهزة

كل ملف هنا بيشتغل لوحده وبأمر واحد. مش محتاج تفهم الكود، بس تتنقل للمجلد وتشغّل الأمر.

## مرة واحدة بس: التجهيز

### 1) تنزيل FFmpeg

FFmpeg هو البرنامج اللي بيقرا ويكتب الفيديو والصوت. معظم القوالب بتستخدمه.

- **ويندوز:** نزّله من https://ffmpeg.org/download.html وفك الضغط، وبعدها ضيف مجلد `bin` للـ PATH.
- **ماك:** `brew install ffmpeg`
- **لينكس (أوبنتو/دبيان):** `sudo apt install ffmpeg`

للتأكد إنه اتثبت: `ffmpeg -version`

### 2) تنزيل بايثون (للقوالب اللي بآخرها .py)

نزّله من https://python.org، ووقت التثبيت علّم على "Add Python to PATH".

### 3) تنزيل مكتبات بايثون

```bash
pip install -r requirements.txt
```

## القوالب

### 1) تحويل نص لصوت: `01_text_to_speech.py`

```bash
python 01_text_to_speech.py --text "السلام عليكم، ده تجربة" --out voice.mp3
python 01_text_to_speech.py --file script.txt --voice ar-EG-SalmaNeural --out voice.mp3
```

بيقبل سرعة: `--rate "+10%"` أسرع، `--rate "-10%"` أبطأ. وبيقبل الأصوات اللي في أول الملف.

### 2) صورة + صوت = فيديو: `02_audio_to_video.sh`

```bash
bash 02_audio_to_video.sh image.jpg voice.mp3 video.mp4
```

بيطلع فيديو بمقاس الصورة نفسه، ومدة الفيديو = مدة الصوت.

### 3) حرق الترجمة على الفيديو: `03_burn_subtitles.sh`

```bash
bash 03_burn_subtitles.sh video.mp4 subs.srt video_subbed.mp4
FONT="Noto Naskh Arabic" bash 03_burn_subtitles.sh video.mp4 subs.srt out.mp4
```

الترجمة بتتحول لجزء من الصورة، يعني هتظهر في أي مشغل. لو العربي طالع مربعات، غيّر الخط لواحد عربي متثبت على الجهاز.

### 4) صور متسلسلة = فيديو: `04_frames_to_video.sh`

```bash
bash 04_frames_to_video.sh frames 30 video.mp4
```

الصور لازم تكون بأسماء مرتبة: `frame_0001.png`, `frame_0002.png`، وهكذا.

### 5) تقطيع ولزق الصوت: `05_audio_cut_concat.sh`

```bash
bash 05_audio_cut_concat.sh cut voice.mp3 00:00:05 00:00:10 cut.mp3
bash 05_audio_cut_concat.sh join joined.mp3 part1.mp3 part2.mp3 part3.mp3
```

أول أمر: ياخد 10 ثواني تبدأ من الثانية 5. تاني أمر: يلزق المقاطع ورا بعض.

### 6) تفريغ صوت لترجمة: `06_transcribe_to_srt.py`

```bash
python 06_transcribe_to_srt.py voice.mp3 --out subs.srt
python 06_transcribe_to_srt.py video.mp4 --model small --language ar
```

أول مرة بيحمّل الموديل (بياخد وقت وحجم). `small` أسرع، `medium` أدق.

### 7) صوت أوفلاين: `07_piper_offline_tts.sh`

```bash
bash 07_piper_offline_tts.sh ar_JO-kareem-medium.onnx script.txt voice.wav
```

محتاج تنزّل ملف الموديل الأول من مستودع أصوات Piper على Hugging Face، وتحط جانبه ملف `.json` بتاعه.

### 8) تعليق صوتي كامل من سكريبت: `08_voiceover_from_script.py`

```bash
python 08_voiceover_from_script.py script.txt --out voiceover.mp3
```

كل سطر في الملف بيتحول لمقطع لوحده، وبعدين بيتلزقوا في ملف واحد. مفيد لما تحب تعدّل جملة واحدة من غير ما تعيد التسجيل كله.

## ترتيب الشغل المعتاد

1. تكتب السكريبت (سطر لكل جملة) في ملف `script.txt`.
2. تشغّل القالب 8 عشان تطلع التعليق الصوتي.
3. تجهّز الصور أو الخلفية.
4. تشغّل القالب 2 عشان تعمل الفيديو.
5. تعمل الترجمة بالقالب 6، وتحرقها بالقالب 3.
