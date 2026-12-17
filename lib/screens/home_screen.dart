import 'package:material_ui/material_ui.dart';

import '../data/reciters.dart';
import '../theme/app_theme.dart';
import '../widgets/mini_player.dart';
import '../widgets/ornaments.dart';
import '../widgets/reciter_card.dart';
import 'surah_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      body: PatternBackground(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Header()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              sliver: SliverGrid.builder(
                itemCount: reciters.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, i) => ReciterCard(
                  reciter: reciters[i],
                  onTap: () => Navigator.of(context).push(SurahListScreen.route(reciters[i])),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.greenDark, AppColors.green],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: PatternBackground(
        color: AppColors.gold,
        opacity: 0.12,
        background: Colors.transparent,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              children: [
                const EightPointStar(
                  size: 46,
                  fill: AppColors.greenDark,
                  child: Icon(Icons.auto_stories_rounded, color: AppColors.goldLight, size: 20),
                ),
                const SizedBox(height: 6),
                const Text(
                  'القرآن الكريم',
                  style: TextStyle(
                    fontFamily: AppFonts.calligraphy,
                    fontWeight: FontWeight.w700,
                    fontSize: 46,
                    height: 1.5,
                    color: AppColors.goldLight,
                  ),
                ),
                const SizedBox(height: 4),
                const GeometricBand(height: 18),
                const SizedBox(height: 12),
                Text(
                  'اختر القارئ واستمع إلى القرآن كاملاً',
                  style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
