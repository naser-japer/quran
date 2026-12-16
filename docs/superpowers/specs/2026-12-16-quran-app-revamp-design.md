# Quran app revamp — design

Date: 2026-12-16
Status: approved by the owner 2026-12-16

## Intent and why

The owner built this Flutter app ("kran") alone in their last year of high
school. It was meant to hold the whole Quran, recited by well-known reciters,
but it only ever showed 6 surah pictures per reciter and always played the
same Al-Fatihah clip. The owner is coming back to it to finish what they
started, make it look like a proper Islamic Quran app, and **publish it on the
Google Play Store**.

## Goals

1. **6 reciters**, with names in Arabic:
   - منصور السالمي — `https://cdn.mp3quran.net/audio/mansour-salimi/r1/`
   - مشاري العفاسي — `https://cdn.mp3quran.net/audio/mishary-alafasy/r1/`
   - ماهر المعيقلي — `https://cdn.mp3quran.net/audio/maher-muaiqly/r1/`
   - ياسر الدوسري — `https://cdn.mp3quran.net/audio/yasser-dosari/r1/`
   - محمد اللحيدان — `https://cdn.mp3quran.net/audio/muhammad-luhaidan/r1/`
   - أحمد النفيس (new) — `https://cdn.mp3quran.net/audio/ahmad-nufais/r1/`

   All are Hafs 'an 'Asim, murattal, 114 surahs, files named `001.mp3` to
   `114.mp3`. Checked on 2026-12-16 (surahs 1, 2 and 114 return `audio/mpeg`).
2. **All 114 surahs** for every reciter. Tapping a surah plays **that surah,
   in full, in the chosen reciter's voice**.
3. **Background playback**: audio keeps playing when the user leaves the app
   or locks the screen, with play/pause and next/previous controls on the lock
   screen and in the notification.
4. **Fully Arabic, right-to-left** interface: reciter names, surah names,
   labels, everything.
5. **A real Islamic design**, replacing the current basic look.
6. **Offline listening**: the user can download surahs to the phone and play
   them with no internet. Each surah has a download button; each reciter has
   a "download all" option that shows the total size first. Downloads keep
   going when the app is in the background, with a progress notification.
   Downloaded surahs are marked, and can be deleted one at a time or per
   reciter to free space. When a surah is downloaded, the player uses the
   file on the phone; otherwise it streams. With no internet and no download,
   the app says so clearly in Arabic instead of failing silently.
7. **Ready for the Play Store** in identity and structure (see below).

End goal (owner's words, summarised): a complete app published on Google
Play, with the whole Quran by the chosen reciters, a beautiful Islamic design,
playback that continues on the lock screen and outside the app, and working
without internet.

## Non-goals (for this round)

- Quran text (mushaf pages / ayah-by-ayah reading).
- More than the 6 reciters above (the structure must make adding more easy).
- Accounts, favourites, bookmarks, or last-position memory beyond the current
  session.
- The actual Play Store submission (store listing, signing key upload, privacy
  policy page). The app will be built so that this is the next step.

## Anti-goals

- Wrong audio: any surah playing the wrong reciter or the wrong surah is a
  failure, even if the app looks great.
- Audio that stops when the screen turns off.
- A design that looks like a generic template or uses non-Islamic imagery.
- Arabic text that is mis-shaped, left-to-right, or in a poor font.

## Decisions made with the owner

- Store target: Google Play Store.
- Language: Arabic only, RTL.
- Design direction (approved): deep green and gold on a cream background;
  Islamic geometric star patterns; the Amiri Arabic font; home screen with a
  decorated "القرآن الكريم" header and reciter cards; a searchable list of
  114 surahs per reciter; a player with large calligraphic surah name,
  progress bar, play/pause, next/previous; a "now playing" mini bar while
  browsing.
- Reciter pictures: the owner wants the reciters' photos, sourced from the
  internet, and has said the reciters won't mind. Keep the existing 5 photos
  and find one for أحمد النفيس.

## Approaches considered

How the surah and reciter data gets into the app:

- **A. Bundle the data in the app (chosen).** The 6 reciters and the 114
  surahs (name, Makki/Madani, ayah count) live in a Dart file. Audio streams
  from mp3quran's CDN. Browsing works with no internet, the app never breaks
  if mp3quran's API changes, and the data is easy to test. Adding a reciter
  means one new line.
- **B. Fetch reciters and surahs from mp3quran's API at startup.** Always
  up to date and could show all 246 reciters, but the app shows nothing when
  offline or if the API changes, and the reciter list would not be curated.
- **C. Put all audio inside the app.** Measured on 2026-12-16 (all 684 files
  exist): Maher 0.71 GB, Yasser 1.44 GB, Luhaidan 1.46 GB, Alafasy 1.72 GB,
  al-Nafis 1.99 GB, al-Salimi 3.39 GB, about 10.7 GB in total. Far beyond
  Google Play's app size limits and most users' free space. Rejected.

Offline listening is therefore done the way other Quran apps do it:
download on demand (goal 6), with option A for the data.

Audio source decision (owner, 2026-12-16): launch with the original
mp3quran.net files. The owner may later switch to self-hosted 64 kbps Opus
copies (they listened to a sample and found 64 kbps indistinguishable; 48 kbps
rejected). That switch ships as a normal app update; keep the audio base URL
in one place so it is a small change. No "replace old downloads" button and no
remote config file are wanted. The owner judged that no permission from
mp3quran.net is needed (the site publishes a public API and states no rules).

Choice: A. It is the most reliable for a store app and matches how the
current app already works (hard-coded reciter list), just complete and correct.

## Technical calls (owner handed these to the builder)

- **Flutter 3.50.3 stable**, Dart 3.14. Keep the existing project (same repo,
  same `lib/` entry point), rewriting the code rather than starting a new repo.
- **Audio:** keep `just_audio` (already used) and add `just_audio_background`
  for lock-screen/notification controls and background playback. Remove the
  unused `audioplayers` package.
- **Downloads:** `background_downloader` package (downloads continue in the
  background with an Android notification). Files saved in the app's own
  storage as `<reciter>/<NNN>.mp3`; a download only counts as done after the
  file is complete, so a cut-off download never plays as a broken surah.
  Downloaded audio is not auto-saved from streaming (no surprise storage use).
- **Playlist:** when a surah is tapped, load that reciter's full 114-surah
  playlist and start at the tapped surah, so next/previous and auto-advance to
  the next surah work everywhere, including the lock screen.
- **Font:** Amiri (SIL Open Font License), bundled in the app as an asset, not
  loaded from the internet at runtime.
- **Patterns and ornaments:** drawn in code (Flutter `CustomPainter`): eight-
  pointed stars (Rub el Hizb style) for surah numbers, a repeating geometric
  border for headers, ornamental frames around reciter photos. No downloaded
  pattern images, so they are sharp at any size and have no licence issues.
- **Reciter photos:** the 5 existing images in `image/`, plus one new photo
  for أحمد النفيس found online. If no usable photo is found, his card uses the
  same ornamental frame with his name in calligraphy, and the owner is told.
- **Arabic numerals:** surah numbers and ayah counts shown in Eastern Arabic
  digits (١٢٣).
- **App identity for the Play Store:** app name "القرآن الكريم"; Android
  application ID changed from `com.example.kran` (rejected by Google Play) to
  a proper one: `com.naserjaper.quran` (confirmed by the owner on
  2026-12-16). It cannot change after publishing.
- **Android:** update the old 2023 Android build setup so it builds with
  current Flutter; add the permissions and service `just_audio_background`
  needs (internet, foreground service for media playback, notifications).
- **Clean-up:** remove the old surah picture assets and unused images; remove
  `android/app/google-services.json` if nothing uses Firebase (nothing in
  `pubspec.yaml` does today).
- **Testing:** unit tests for the data (114 surahs, ayah counts sum to 6236,
  every reciter URL builds `.../001.mp3` to `.../114.mp3` correctly) and
  widget tests for the screens. Visual checks through the web build with
  screenshots. A release APK built in the cloud session so the owner can
  install it on a phone.

## Repository and release

- Code style: the owner's old code carries no weight; rewrite freely for
  clarity, including features, functions and packages.
- When done and verified, the new code replaces the old code on the `main`
  branch on GitHub, and the README is rewritten to describe the app (in
  Arabic and English).
- Next step after this build: publishing on Google Play (signing key, store
  listing, privacy policy) together with the owner.

## Left to the builder

- Exact colours, spacing, and pattern details within the approved direction.
- File layout under `lib/` and naming (clear English names replacing `first`,
  `second`, `pirson`, `detal`).
- App icon refresh, if time allows, in the same green-and-gold style.
