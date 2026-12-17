import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/reciters.dart';
import '../theme/app_theme.dart';
import '../util/arabic.dart';
import '../widgets/mini_player.dart';
import '../widgets/ornaments.dart';
import '../widgets/surah_tile.dart';
import 'player_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key, required this.reciter});

  final Reciter reciter;

  static Route<void> route(Reciter reciter) =>
      MaterialPageRoute(builder: (_) => SurahListScreen(reciter: reciter));

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final reciter = widget.reciter;
    final results = searchSurahs(_query);
    return Scaffold(
      appBar: AppBar(
        title: Text(reciter.name),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(18),
          child: Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: GeometricBand(height: 12),
          ),
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: PatternBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'ابحث عن سورة أو رقمها',
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.green),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: scope.downloads,
              builder: (context, _) {
                final count = scope.downloads.downloadedCount(reciter);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      if (count < 114)
                        TextButton.icon(
                          onPressed: () => _confirmDownloadAll(context),
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('تحميل الكل'),
                        ),
                      if (count > 0)
                        TextButton.icon(
                          onPressed: () => _confirmDeleteAll(context, count),
                          style: TextButton.styleFrom(foregroundColor: AppColors.inkMuted),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text('حذف التحميلات (${toArabicDigits(count)})'),
                        ),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Text('لا توجد سورة بهذا الاسم', style: TextStyle(color: AppColors.inkMuted)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => SurahTile(
                        reciter: reciter,
                        surah: results[i],
                        onTap: () {
                          scope.player.playSurah(reciter, results[i].number);
                          Navigator.of(context).push(PlayerScreen.route());
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDownloadAll(BuildContext context) async {
    final downloads = AppScope.of(context).downloads;
    final reciter = widget.reciter;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحميل كل السور'),
        content: Text(
          'سيتم تحميل القرآن كاملاً (١١٤ سورة) بصوت ${reciter.name}، '
          'بحجم تقريبي ${formatBytesArabic(reciter.approxTotalBytes)}.\n'
          'تأكد من وجود مساحة كافية واتصال جيد بالإنترنت.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تحميل')),
        ],
      ),
    );
    if (yes ?? false) await downloads.downloadAll(reciter);
  }

  Future<void> _confirmDeleteAll(BuildContext context, int count) async {
    final downloads = AppScope.of(context).downloads;
    final reciter = widget.reciter;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف التحميلات'),
        content: Text('سيتم حذف ${surahCountArabic(count)} بصوت ${reciter.name} من الجهاز.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف الكل')),
        ],
      ),
    );
    if (yes ?? false) await downloads.deleteAll(reciter);
  }
}
