import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../services/quran_player.dart';
import '../theme/app_theme.dart';
import '../util/arabic.dart';
import '../widgets/ornaments.dart';
import '../widgets/reciter_photo.dart';
import '../widgets/surah_tile.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const PlayerScreen());

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    return Scaffold(
      key: const Key('player-screen'),
      backgroundColor: AppColors.greenDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('القرآن الكريم'),
      ),
      extendBodyBehindAppBar: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.green, AppColors.greenDark],
          ),
        ),
        child: PatternBackground(
          color: AppColors.gold,
          opacity: 0.08,
          background: Colors.transparent,
          child: SafeArea(
            child: ListenableBuilder(
              listenable: player,
              builder: (context, _) {
                final now = player.current;
                if (now == null) return const SizedBox.shrink();
                return LayoutBuilder(
                  builder: (context, size) {
                    final photoHeight = (size.maxHeight * 0.34).clamp(140.0, 300.0);
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: size.maxHeight - 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ReciterPhoto(reciter: now.reciter, width: photoHeight * 0.8, height: photoHeight),
                            Column(
                              children: [
                                const Text('سورة', style: TextStyle(fontSize: 16, color: AppColors.goldLight)),
                                Text(
                                  now.surah.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: AppFonts.calligraphy,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 48,
                                    height: 1.5,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  now.reciter.name,
                                  style: const TextStyle(fontSize: 18, color: AppColors.goldLight),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  surahDetails(now.surah),
                                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                            const GeometricBand(height: 14),
                            const _ProgressBar(),
                            const _Controls(),
                            _CurrentDownload(now: now),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      initialData: player.position,
      builder: (context, snapshot) {
        final total = player.duration ?? Duration.zero;
        var position = snapshot.data ?? Duration.zero;
        if (position > total) position = total;
        final max = total.inMilliseconds.toDouble();
        return Column(
          children: [
            Slider(
              value: max > 0 ? position.inMilliseconds.toDouble() : 0,
              max: max > 0 ? max : 1,
              onChanged: max > 0 ? (v) => player.seek(Duration(milliseconds: v.round())) : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatDurationArabic(position), style: const TextStyle(color: Colors.white70)),
                  Text(
                    total == Duration.zero ? '--:--' : formatDurationArabic(total),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    // In a right-to-left layout "previous" sits on the right and "next" on the
    // left, so the arrows point the way the list moves.
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const Key('player-previous'),
          tooltip: 'السورة السابقة',
          iconSize: 40,
          color: Colors.white,
          onPressed: player.previous,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        const SizedBox(width: 20),
        Material(
          color: AppColors.gold,
          shape: const CircleBorder(side: BorderSide(color: AppColors.goldLight, width: 3)),
          child: IconButton(
            key: const Key('player-toggle'),
            tooltip: player.playing ? 'إيقاف مؤقت' : 'تشغيل',
            iconSize: 48,
            color: AppColors.greenDark,
            padding: const EdgeInsets.all(14),
            onPressed: player.togglePlay,
            icon: Icon(player.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
          ),
        ),
        const SizedBox(width: 20),
        IconButton(
          key: const Key('player-next'),
          tooltip: 'السورة التالية',
          iconSize: 40,
          color: Colors.white,
          onPressed: player.next,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
      ],
    );
  }
}

class _CurrentDownload extends StatelessWidget {
  const _CurrentDownload({required this.now});

  final NowPlaying now;

  @override
  Widget build(BuildContext context) {
    final downloads = AppScope.of(context).downloads;
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) {
        final reciter = now.reciter, surah = now.surah.number;
        if (downloads.isDownloaded(reciter, surah)) {
          return const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.offline_pin_rounded, color: AppColors.gold, size: 18),
              SizedBox(width: 6),
              Text('محمّلة على الجهاز', style: TextStyle(color: AppColors.goldLight)),
            ],
          );
        }
        final progress = downloads.progress(reciter, surah);
        if (progress != null) {
          return Text(
            'جارٍ التحميل… ${toArabicDigits((progress * 100).round())}٪',
            style: const TextStyle(color: AppColors.goldLight),
          );
        }
        return TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
          onPressed: () => downloads.download(reciter, surah),
          icon: const Icon(Icons.download_for_offline_outlined),
          label: const Text('تحميل للاستماع بدون إنترنت'),
        );
      },
    );
  }
}
