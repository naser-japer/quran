import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../screens/player_screen.dart';
import '../theme/app_theme.dart';
import '../util/arabic.dart';
import 'ornaments.dart';

/// A bar at the bottom of the screen while a surah is playing.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = AppScope.of(context).player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final now = player.current;
        if (now == null) return const SizedBox.shrink();
        return Material(
          key: const Key('mini-player'),
          color: AppColors.greenDark,
          child: InkWell(
            onTap: () => Navigator.of(context).push(PlayerScreen.route()),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      EightPointStar(
                        size: 40,
                        fill: AppColors.green,
                        child: Text(
                          toArabicDigits(now.surah.number),
                          style: const TextStyle(color: AppColors.goldLight, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              now.surah.name,
                              style: const TextStyle(
                                fontFamily: AppFonts.calligraphy,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                                color: Colors.white,
                                height: 1.3,
                              ),
                            ),
                            Text(
                              now.reciter.name,
                              style: const TextStyle(fontSize: 12, color: AppColors.goldLight),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('mini-player-toggle'),
                        tooltip: player.playing ? 'إيقاف مؤقت' : 'تشغيل',
                        onPressed: player.togglePlay,
                        iconSize: 36,
                        color: AppColors.gold,
                        icon: Icon(player.playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
