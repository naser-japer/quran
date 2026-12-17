import 'package:material_ui/material_ui.dart';

import '../data/reciters.dart';
import '../theme/app_theme.dart';
import 'ornaments.dart';

/// The reciter's photo inside a gold arch, or their name in calligraphy when
/// there is no photo.
class ReciterPhoto extends StatelessWidget {
  const ReciterPhoto({super.key, required this.reciter, required this.width, required this.height});

  final Reciter reciter;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final photo = reciter.photoAsset;
    return SizedBox(
      width: width,
      height: height,
      child: OrnamentalFrame(
        child: photo != null
            ? Image.asset(photo, fit: BoxFit.cover, alignment: Alignment.topCenter, width: width, height: height)
            : Container(
                key: const Key('photo-fallback'),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.green, AppColors.greenDark],
                  ),
                ),
                child: PatternBackground(
                  color: AppColors.gold,
                  opacity: 0.18,
                  background: Colors.transparent,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
                      child: Text(
                        reciter.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.calligraphy,
                          fontWeight: FontWeight.w700,
                          fontSize: width * 0.17,
                          height: 1.4,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
