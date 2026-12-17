import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/reciters.dart';
import '../theme/app_theme.dart';
import '../util/arabic.dart';
import 'reciter_photo.dart';

class ReciterCard extends StatelessWidget {
  const ReciterCard({super.key, required this.reciter, required this.onTap});

  final Reciter reciter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final downloads = AppScope.of(context).downloads;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 2,
      shadowColor: AppColors.green.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.goldLight),
          ),
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, size) => ReciterPhoto(
                    reciter: reciter,
                    width: size.maxHeight * 0.8,
                    height: size.maxHeight,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                reciter.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.calligraphy,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: AppColors.green,
                ),
              ),
              ListenableBuilder(
                listenable: downloads,
                builder: (context, _) {
                  final count = downloads.downloadedCount(reciter);
                  return Text(
                    count == 0 ? 'استماع مباشر' : 'المحمّل: ${surahCountArabic(count)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
