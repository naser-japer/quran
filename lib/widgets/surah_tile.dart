import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/reciters.dart';
import '../data/surahs.dart';
import '../theme/app_theme.dart';
import '../util/arabic.dart';
import 'ornaments.dart';

/// «مكية · ٧ آيات» / «مدنية · ٢٨٦ آية».
String surahDetails(Surah surah) {
  final n = surah.ayahCount;
  final word = n >= 3 && n <= 10 ? 'آيات' : 'آية';
  return '${surah.isMakki ? 'مكية' : 'مدنية'} · ${toArabicDigits(n)} $word';
}

class SurahTile extends StatelessWidget {
  const SurahTile({super.key, required this.reciter, required this.surah, required this.onTap});

  final Reciter reciter;
  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([scope.player, scope.downloads]),
      builder: (context, _) {
        final now = scope.player.current;
        final isCurrent = now != null && now.reciter.slug == reciter.slug && now.surah.number == surah.number;
        return Material(
          color: isCurrent ? AppColors.parchment : Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isCurrent ? AppColors.gold : AppColors.goldLight.withValues(alpha: 0.6)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  EightPointStar(
                    size: 46,
                    fill: isCurrent ? AppColors.gold : AppColors.cream,
                    color: isCurrent ? AppColors.green : AppColors.gold,
                    child: Text(
                      toArabicDigits(surah.number),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isCurrent ? Colors.white : AppColors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          surah.name,
                          style: const TextStyle(
                            fontFamily: AppFonts.calligraphy,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            height: 1.4,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(surahDetails(surah), style: const TextStyle(fontSize: 13, color: AppColors.inkMuted)),
                      ],
                    ),
                  ),
                  if (isCurrent && scope.player.playing)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 4),
                      child: Icon(Icons.graphic_eq_rounded, color: AppColors.gold),
                    ),
                  DownloadButton(reciter: reciter, surah: surah.number),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Download / progress / downloaded state of one surah.
class DownloadButton extends StatelessWidget {
  const DownloadButton({super.key, required this.reciter, required this.surah});

  final Reciter reciter;
  final int surah;

  @override
  Widget build(BuildContext context) {
    final downloads = AppScope.of(context).downloads;
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) {
        if (downloads.isDownloaded(reciter, surah)) {
          return IconButton(
            key: Key('downloaded-$surah'),
            tooltip: 'محمّلة — اضغط للحذف',
            icon: const Icon(Icons.offline_pin_rounded, color: AppColors.gold),
            onPressed: () => _confirmDelete(context),
          );
        }
        final progress = downloads.progress(reciter, surah);
        if (progress != null) {
          return IconButton(
            key: Key('progress-$surah'),
            tooltip: 'إلغاء التحميل',
            onPressed: () => downloads.cancel(reciter, surah),
            icon: SizedBox.square(
              dimension: 24,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress > 0 ? progress : null,
                    strokeWidth: 2.5,
                    color: AppColors.gold,
                  ),
                  const Icon(Icons.close_rounded, size: 14, color: AppColors.inkMuted),
                ],
              ),
            ),
          );
        }
        return IconButton(
          key: Key('download-$surah'),
          tooltip: 'تحميل للاستماع بدون إنترنت',
          icon: const Icon(Icons.download_for_offline_outlined, color: AppColors.green),
          onPressed: () => downloads.download(reciter, surah),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final downloads = AppScope.of(context).downloads;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السورة من الجهاز؟'),
        content: Text('سيتم حذف ${surahs[surah - 1].name} بصوت ${reciter.name}، ويمكنك الاستماع إليها عبر الإنترنت.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (yes ?? false) await downloads.delete(reciter, surah);
  }
}
