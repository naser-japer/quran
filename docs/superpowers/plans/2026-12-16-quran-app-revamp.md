# Quran App Revamp Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the old "kran" Flutter app into a Play-Store-ready, fully Arabic Quran player: 6 reciters × 114 surahs, background/lock-screen playback, offline downloads, Islamic green-and-gold design.

**Architecture:** Bundled Dart data (reciters, surahs) + two services behind small interfaces (`QuranPlayer` for audio, `DownloadStore` for offline files) so screens can be widget-tested with fakes. Audio streams from mp3quran's CDN or plays the downloaded file. Platform folders are regenerated with current Flutter.

**Tech Stack:** Flutter 3.50.3 / Dart 3.14, `material_ui` (replaces deprecated `package:flutter/material.dart`), `just_audio` 0.10.x, `just_audio_background`, `background_downloader` 9.x, `path_provider`, Amiri + Tajawal fonts (OFL, bundled).

**Spec:** `docs/superpowers/specs/2026-12-16-quran-app-revamp-design.md`

## Global Constraints

- App name on device: `القرآن الكريم`. Android application ID / iOS bundle ID: `com.naserjaper.quran`. Dart package name: `quran`.
- All UI text in Arabic, RTL (`Locale('ar')`, `Directionality` from localizations). Numbers shown in Eastern Arabic digits (٠١٢٣٤٥٦٧٨٩).
- Audio URL: `https://cdn.mp3quran.net/audio/<slug>/r1/<NNN>.mp3`, NNN zero-padded to 3. The host prefix `https://cdn.mp3quran.net/audio/` is defined in exactly one constant.
- Reciters, in this order (slug — Arabic name — measured full size in bytes ≈):
  `mansour-salimi` منصور السالمي 3.39 GB · `mishary-alafasy` مشاري العفاسي 1.72 GB · `maher-muaiqly` ماهر المعيقلي 0.71 GB · `yasser-dosari` ياسر الدوسري 1.44 GB · `muhammad-luhaidan` محمد اللحيدان 1.46 GB · `ahmad-nufais` أحمد النفيس 1.99 GB.
- Colours: deep green `#0F4C3A`, darker green `#0A3328`, gold `#C9A227`, cream background `#FBF6E9`, ink `#1E2B26`.
- Patterns/ornaments drawn with `CustomPainter`; no downloaded pattern images.
- No auto-caching of streamed audio. No remote config. No "replace old downloads" button.
- Code in clear English identifiers; old names (`first`, `second`, `pirson`, `detal`, `categore`) disappear.

## Review Focus

1. Playing a surah while offline that is not downloaded → Arabic message «لا يوجد اتصال بالإنترنت، ولم يتم تحميل هذه السورة», no crash, no silent spinner. (Task 5 test)
2. A download interrupted half-way → surah is NOT marked downloaded and plays from the stream next time. (Task 4 test: only completed tasks count; partial file deleted)
3. Tapping surah 114 then "next" → stops at the end, no wrap to an error. Tapping surah 1 then "previous" → restarts surah 1. (Task 5 test)
4. Switching reciter while another reciter is playing → the new reciter's playlist replaces the old one fully; the mini player shows the new reciter. (Task 5 test)
5. Searching surahs with or without hamza/alef variants and "ال" (e.g. «بقرة», «البقرة», «الاسراء» vs «الإسراء») and by number → finds the surah. (Task 2 test)

---

### Task 1: Fresh project skeleton (platforms, identity, dependencies, fonts, assets)

**Files:**
- Regenerate: `android/`, `ios/`, `web/` via `flutter create --org com.naserjaper --project-name quran --platforms android,ios,web` in a temp dir, copied over.
- Delete: `linux/`, `windows/`, `android/app/google-services.json` (Firebase unused), `lib/class.dart`, `lib/secondpage.dart`, `lib/thirdpage.dart`, unused images (`image/` folder entirely after photos are moved).
- Create: `assets/fonts/Amiri-Regular.ttf`, `Amiri-Bold.ttf`, `Tajawal-Regular.ttf`, `Tajawal-Bold.ttf` (from `github.com/google/fonts` `ofl/`), their `OFL.txt` licences; `assets/reciters/<slug>.jpg` (5 existing photos renamed: imagw.jpg→mansour-salimi, download.jpeg→mishary-alafasy, 270px-Maher…→maher-muaiqly, 276px-Yasser…→yasser-dosari, download (1).jpeg→muhammad-luhaidan).
- Modify: `pubspec.yaml` (name `quran`, deps, fonts, assets, version `2.0.0+2`), `lib/main.dart` (temporary minimal app), `test/widget_test.dart` (replace).
- Android: `AndroidManifest.xml` label `القرآن الكريم`; permissions INTERNET, WAKE_LOCK, FOREGROUND_SERVICE, FOREGROUND_SERVICE_MEDIA_PLAYBACK, FOREGROUND_SERVICE_DATA_SYNC, POST_NOTIFICATIONS; `com.ryanheise.audioservice.AudioService` service (`foregroundServiceType="mediaPlayback"`, exported, MediaBrowserService intent filter) and `com.ryanheise.audioservice.MediaButtonReceiver`; `MainActivity` extends `com.ryanheise.audioservice.AudioServiceActivity`.
- iOS: `Info.plist` `CFBundleDisplayName` `القرآن الكريم`, `UIBackgroundModes` = `audio`.

- [ ] Step 1: Install Android SDK (cmdline-tools from dl.google.com, platform + build-tools Flutter asks for), accept licences, `flutter doctor` shows Android toolchain OK.
- [ ] Step 2: Regenerate platforms, apply the manifest/Info.plist/MainActivity changes, move photos and fonts, write pubspec.
- [ ] Step 3: Test `test/smoke_test.dart`: pumping `QuranApp` renders text `القرآن الكريم`. Run `flutter test` → PASS.
- [ ] Step 4: `flutter analyze` → no issues; `flutter build apk --debug` → succeeds.
- [ ] Step 5: Commit "Regenerate project for Flutter 3.50 with new identity".

### Task 2: Data — surahs, reciters, Arabic digits, search

**Files:** Create `lib/data/surahs.dart`, `lib/data/reciters.dart`, `lib/util/arabic.dart`; Test `test/data_test.dart`, `test/arabic_test.dart`.

**Interfaces (Produces):**
- `class Surah { final int number; final String name; final bool isMakki; final int ayahCount; }` and `const List<Surah> surahs` (114, in order). Names from mp3quran `/api/v3/suwar?language=ar`; Makki flag from its `makkia`; ayah counts standard Hafs.
- `class Reciter { final String slug; final String name; final String photoAsset; final int approxTotalBytes; Uri surahUrl(int surahNumber); }`, `const String audioHost = 'https://cdn.mp3quran.net/audio/';`, `const List<Reciter> reciters`.
- `String toArabicDigits(int n)`; `String normalizeArabic(String s)` (strip tashkeel, unify أإآ→ا, ة→ه, ى→ي, drop leading «ال», drop spaces); `List<Surah> searchSurahs(String query)` (empty → all; digits, Western or Eastern → by number; else normalized substring); `String formatBytesArabic(int bytes)` → e.g. «١٫٧ جيجابايت» / «٢٦٨ ميجابايت».

- [ ] Step 1: Tests: `surahs.length == 114`; sum of `ayahCount == 6236`; `surahs[0].name == 'الفاتحة' && surahs[0].ayahCount == 7 && surahs[0].isMakki`; `surahs[1].name == 'البقرة' && surahs[1].ayahCount == 286 && !surahs[1].isMakki`; `surahs[113].name == 'الناس' && ayahCount == 6`; numbers are 1..114 in order. `reciters.length == 6`, slugs as in Global Constraints; `reciters.first.surahUrl(1).toString() == 'https://cdn.mp3quran.net/audio/mansour-salimi/r1/001.mp3'`; `surahUrl(114)` ends `/114.mp3`; `surahUrl(0)` and `surahUrl(115)` throw `RangeError`. `toArabicDigits(114) == '١١٤'`. Search: `'بقرة'`, `'البقرة'` → first result number 2; `'الاسراء'` → 17; `'١٨'` and `'18'` → 18; `''` → 114 results.
- [ ] Step 2: Run → FAIL (missing files).
- [ ] Step 3: Implement.
- [ ] Step 4: Run `flutter test` → PASS.
- [ ] Step 5: Commit "Add surah and reciter data with Arabic helpers".

### Task 3: Theme and Islamic ornaments

**Files:** Create `lib/theme/app_theme.dart` (`ThemeData buildAppTheme()`, `abstract final class AppColors` with the Global colours), `lib/widgets/ornaments.dart`: `EightPointStar({required Widget child, double size, Color color})` (Rub el Hizb: two overlapping squares, number centered), `GeometricBand({double height})` (repeating star-and-cross strip), `PatternBackground({required Widget child, double opacity})` (faint tiled 8-fold pattern), `OrnamentalFrame({required Widget child})` (gold double border with corner stars, oval/arched clip for photos). Test `test/ornaments_test.dart`.

- [ ] Step 1: Tests: each widget pumps without error at 0 and normal sizes; `EightPointStar` shows its child text; theme `fontFamily == 'Tajawal'`, `scaffoldBackgroundColor == AppColors.cream`.
- [ ] Step 2: Run → FAIL. Step 3: Implement. Step 4: Run → PASS.
- [ ] Step 5: Commit "Add theme and Islamic geometric ornaments".

### Task 4: Offline downloads service

**Files:** Create `lib/services/download_store.dart`; Test `test/download_store_test.dart`.

**Interfaces (Produces):**
- `abstract class DownloadStore extends ChangeNotifier { bool isDownloaded(Reciter r, int surah); double? progress(Reciter r, int surah); /* null = not downloading */ Future<void> download(Reciter r, int surah); Future<void> downloadAll(Reciter r); Future<void> cancel(Reciter r, int surah); Future<void> delete(Reciter r, int surah); Future<void> deleteAll(Reciter r); int downloadedCount(Reciter r); String? localPath(Reciter r, int surah); }`
- `class FileDownloadStore implements DownloadStore` using `background_downloader` (`FileDownloader`), files at `<app documents>/audio/<slug>/<NNN>.mp3`, task group `quran`, notifications (Arabic text: «جارٍ تحميل {surah} — {reciter}» / «اكتمل التحميل»), run in foreground for large files. On startup scans the folder to rebuild the downloaded set. Downloads go to a `.part` filename and are renamed only on `TaskStatus.complete`; failed/cancelled → `.part` deleted.
- Pure helper `String relativeAudioPath(Reciter r, int surah)` → `'audio/<slug>/<NNN>.mp3'` (tested).

- [ ] Step 1: Tests: `relativeAudioPath`; with a temp dir and an injected fake downloader: complete task → `isDownloaded` true and file at final path; failed task → false and no `.part` left; `deleteAll` removes the folder and `downloadedCount == 0`; rebuilding from a folder containing `001.mp3` and `002.mp3.part` → only surah 1 downloaded.
- [ ] Step 2: FAIL. Step 3: Implement (inject the downloader behind a tiny interface for tests). Step 4: PASS.
- [ ] Step 5: Commit "Add offline download store".

### Task 5: Audio player service

**Files:** Create `lib/services/quran_player.dart`; Test `test/quran_player_test.dart`.

**Interfaces (Produces):**
- `class NowPlaying { final Reciter reciter; final Surah surah; }`
- `abstract class QuranPlayer extends ChangeNotifier { NowPlaying? get current; bool get playing; Duration get position; Duration? get duration; Stream<Duration> get positionStream; String? get errorMessage; Future<void> playSurah(Reciter r, int surahNumber); Future<void> togglePlay(); Future<void> seek(Duration d); Future<void> next(); Future<void> previous(); }`
- `class JustAudioQuranPlayer implements QuranPlayer`: `playSurah` builds all 114 `AudioSource`s for the reciter (local file via `DownloadStore.localPath` if present, else `Uri` from `surahUrl`), each tagged with `MediaItem(id: '<slug>/<n>', title: surah name, artist: reciter name, album: 'القرآن الكريم')`, `setAudioSources(..., initialIndex: n-1)`, plays. Loop mode off. `previous` on the first surah seeks to zero. Playback errors set `errorMessage` to the offline message from Review Focus #1 (any network/source error) and notify. `main.dart` calls `JustAudioBackground.init(androidNotificationChannelId: 'com.naserjaper.quran.audio', androidNotificationChannelName: 'تلاوة القرآن', androidNotificationOngoing: true)`.
- Pure helper `List<Uri> playlistUris(Reciter r, DownloadStore store)` (tested).

- [ ] Step 1: Tests: `playlistUris` returns 114 entries, entry 0 is a `file://` URI when surah 1 is downloaded, entry 1 the CDN URL otherwise; with a fake `AudioPlayer` wrapper: switching reciter replaces the queue (Review Focus #4); `next` at 114 does not throw and stays at 114; `previous` at 1 seeks to zero (Review Focus #3); a source error yields the Arabic offline message (Review Focus #1).
- [ ] Step 2: FAIL. Step 3: Implement (thin wrapper interface around `AudioPlayer` for testability). Step 4: PASS.
- [ ] Step 5: Commit "Add background-capable Quran player".

### Task 6: Screens — home, surah list, player, mini player

**Files:** Create `lib/app.dart` (`QuranApp({QuranPlayer? player, DownloadStore? downloads})`, `AppScope` InheritedWidget exposing both), `lib/screens/home_screen.dart`, `lib/screens/surah_list_screen.dart`, `lib/screens/player_screen.dart`, `lib/widgets/reciter_card.dart`, `lib/widgets/surah_tile.dart`, `lib/widgets/mini_player.dart`; Modify `lib/main.dart`; Test `test/screens_test.dart` (fakes for both services).

Behaviour:
- Home: `PatternBackground`, header with `GeometricBand` and «القرآن الكريم» in Amiri, subtitle «اختر القارئ»; 2-column grid of `ReciterCard` (photo in `OrnamentalFrame`, name in Amiri, «{n} سورة محمّلة» when > 0). Tap → surah list.
- Surah list: app bar with reciter name; search field «ابحث عن سورة أو رقمها»; header button «تحميل الكل» opening a confirm dialog showing `formatBytesArabic(approxTotalBytes)`, and «حذف التحميلات» when any are downloaded; `SurahTile`: `EightPointStar` number, name (Amiri), «مكية/مدنية · {n} آية» (آيات for 3–10, آية otherwise), trailing download icon / progress ring / downloaded check (long-press or menu → delete). Highlight the tile currently playing. Tap → `playSurah` and open the player.
- Player: reciter photo in frame, surah name large (Amiri), reciter name, slider with Arabic time labels, previous / play-pause / next (RTL-correct icons), download button for the current surah. Shows `errorMessage` in a SnackBar.
- Mini player at the bottom of home and list whenever `current != null`: surah — reciter, play/pause; tap → player.

- [ ] Step 1: Tests: home shows all 6 Arabic reciter names; tapping «مشاري العفاسي» shows 114 tiles reachable by scrolling and the title; typing «الكهف» leaves one tile with «مكية · ١١٠ آية»; tapping a tile calls `playSurah(reciters[1], n)` on the fake and the mini player shows the surah name; «تحميل الكل» dialog shows «١٫٧ جيجابايت»; fake error → SnackBar with the offline text; the whole tree is RTL (`Directionality.of == TextDirection.rtl`).
- [ ] Step 2: FAIL. Step 3: Implement. Step 4: PASS; `flutter analyze` clean.
- [ ] Step 5: Visual check: `flutter build web`, serve, Playwright screenshots of home, list, player at phone size (390×844); fix anything ugly.
- [ ] Step 6: Commit "Build the new Arabic Islamic interface".

### Task 7: Photo for أحمد النفيس, app icon, release APK

**Files:** Create `assets/reciters/ahmad-nufais.jpg` (found online; if none usable, `Reciter.photoAsset` null and `ReciterCard` falls back to his name in calligraphy inside the frame — test for the fallback), `assets/icon/icon.png` (1024², green/gold star with «ق», rendered with a Flutter test-time `PictureRecorder` script or Python), `flutter_launcher_icons` config; Modify `pubspec.yaml`.

- [ ] Step 1: Find and add the photo (or keep fallback). Test: a reciter with null photo renders its name inside `OrnamentalFrame`.
- [ ] Step 2: Generate launcher icons; `flutter build apk --release` (debug-signed; Play signing is the next phase) → APK built; record size.
- [ ] Step 3: Commit "Add al-Nafis photo, app icon".

### Task 8: README, merge to main

- [ ] Step 1: Rewrite `README.md` (Arabic first, then English): what the app does, screenshots from Task 6 in `docs/screenshots/`, features, reciters, audio source credit (mp3quran.net), how to build, project structure, licence notes for fonts.
- [ ] Step 2: Full `flutter test` + `flutter analyze` → clean.
- [ ] Step 3: Commit, push branch, fast-forward/merge into `main` and push `main` (owner asked for the new code to replace the old on GitHub). Attach the release APK to a GitHub release `v2.0.0` so the owner can install it.
