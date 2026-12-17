<div dir="rtl" align="center">

# القرآن الكريم

تطبيق للاستماع إلى القرآن الكريم كاملاً بأصوات نخبة من القرّاء — عبر الإنترنت أو بدون إنترنت.

### [⬇️ تحميل التطبيق لأندرويد · Download for Android (APK)](https://github.com/naser-japer/quran/releases/latest)

<img src="docs/screenshots/home.png" width="240" alt="الشاشة الرئيسية"> <img src="docs/screenshots/surahs.png" width="240" alt="قائمة السور"> <img src="docs/screenshots/player.png" width="240" alt="المشغّل">

</div>

<div dir="rtl">

## المزايا

- **القرآن كاملاً:** جميع السور الـ١١٤ لكل قارئ، تُتلى كاملة بصوت القارئ الذي اخترته.
- **الاستماع بدون إنترنت:** حمّل سورة واحدة أو المصحف كاملاً، ويستمر التحميل في الخلفية مع إشعار يوضّح التقدّم.
- **التشغيل في الخلفية:** تستمر التلاوة عند الخروج من التطبيق أو قفل الشاشة، مع أزرار التحكم في شاشة القفل والإشعارات.
- **الانتقال التلقائي:** عند انتهاء السورة تبدأ السورة التالية، مع أزرار السورة السابقة والتالية.
- **البحث:** ابحث عن السورة باسمها (بـ«ال» أو بدونها، وبالهمزة أو بدونها) أو برقمها.
- **تصميم إسلامي:** ألوان الأخضر والذهبي، وزخارف هندسية ونجمة ثمانية مرسومة برمجياً، وخط «أميري» للأسماء القرآنية.
- **عربي بالكامل** ومن اليمين إلى اليسار.

## القرّاء

| القارئ | حجم المصحف كاملاً |
|---|---|
| منصور السالمي | ٣٫٤ جيجابايت |
| مشاري العفاسي | ١٫٧ جيجابايت |
| ماهر المعيقلي | ٠٫٧ جيجابايت |
| ياسر الدوسري | ١٫٤ جيجابايت |
| محمد اللحيدان | ١٫٥ جيجابايت |
| أحمد النفيس | ٢٫٠ جيجابايت |

جميع التلاوات برواية حفص عن عاصم (مرتّل). حجم التطبيق نفسه صغير، ولا تُحفظ التلاوات على الجهاز إلا عند تحميلها.

## مصدر التلاوات

التلاوات من موقع [mp3quran.net](https://www.mp3quran.net)، جزاهم الله خيراً.

</div>

---

## English

**Al-Quran Al-Kareem** is a Flutter app for listening to the whole Quran by six well-known reciters, online or offline. The interface is fully Arabic and right-to-left.

**[Download the latest Android APK](https://github.com/naser-japer/quran/releases/latest)**: open the file on your phone and allow installing from unknown sources when asked.

### Features

- **All 114 surahs** for every reciter. Each surah plays in full in the chosen reciter's voice.
- **Offline listening:** download one surah or a reciter's whole Quran. Downloads continue in the background with a progress notification.
- **Background playback:** keeps playing when you leave the app or lock the phone, with lock-screen and notification controls.
- **Auto-advance** to the next surah, plus previous and next buttons.
- **Search** by surah name (tolerant of «ال» and hamza spellings) or by number, in Western or Arabic digits.
- **Islamic design:** green and gold, geometric patterns and eight-pointed stars drawn in code, and the Amiri font for Quranic names.

### How it works

- The surah and reciter data is built into the app (`lib/data/`), so browsing works without internet.
- Audio streams from `https://cdn.mp3quran.net/audio/<reciter>/r1/<NNN>.mp3`. The host is set in one constant (`audioHost` in `lib/data/reciters.dart`).
- Downloaded surahs are saved in the app's own storage as `audio/<reciter>/<NNN>.mp3` and played from there.

### Project structure

```
lib/
  main.dart                  starts the audio and download services
  app.dart                   root widget, theme, Arabic locale
  data/                      114 surahs, the reciters
  services/
    quran_player.dart        playback logic (queue, next/previous, errors)
    just_audio_engine.dart   just_audio + lock-screen controls
    download_store.dart      offline downloads bookkeeping
    background_audio_downloader.dart  background_downloader adapter
  screens/                   home, surah list, player
  widgets/                   ornaments, reciter card, surah tile, mini player
  theme/                     colours and fonts
  util/arabic.dart           Arabic digits, search, sizes, durations
tool/
  preview_main.dart          web preview with sample data (for screenshots)
  make_icon.dart             draws the app icon
```

### Build and run

Requires Flutter 3.50 or newer.

```bash
flutter pub get
flutter test
flutter run                      # on a connected Android phone or emulator
flutter build appbundle          # for Google Play
```

The iOS project is included. Building it needs a Mac with Xcode.

To preview the screens in a browser with sample data:

```bash
flutter run -d chrome -t tool/preview_main.dart
```

### Credits and licences

- Recitations: [mp3quran.net](https://www.mp3quran.net)
- Fonts: [Amiri](https://github.com/aliftype/amiri) and [Tajawal](https://fonts.google.com/specimen/Tajawal), both under the SIL Open Font License (`assets/fonts/*/OFL.txt`)
- The app collects no personal data.
