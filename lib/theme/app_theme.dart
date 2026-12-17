import 'package:material_ui/material_ui.dart';

/// The app's palette: deep green and gold on cream.
abstract final class AppColors {
  static const green = Color(0xFF0F4C3A);
  static const greenDark = Color(0xFF0A3328);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFE8D28A);
  static const cream = Color(0xFFFBF6E9);
  static const parchment = Color(0xFFF3EAD3);
  static const ink = Color(0xFF1E2B26);
  static const inkMuted = Color(0xFF5C6B64);
}

/// Font families bundled in `assets/fonts/`.
abstract final class AppFonts {
  /// Classic naskh for Quranic names and titles.
  static const calligraphy = 'Amiri';

  /// Clean sans for everything else.
  static const ui = 'Tajawal';
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.green,
    onPrimary: Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.greenDark,
    surface: AppColors.cream,
    onSurface: AppColors.ink,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppFonts.ui,
    scaffoldBackgroundColor: AppColors.cream,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.green,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.calligraphy,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.goldLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.goldLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.6),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.gold,
      inactiveTrackColor: Color(0x33C9A227),
      thumbColor: AppColors.gold,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.greenDark,
      contentTextStyle: TextStyle(fontFamily: AppFonts.ui, color: Colors.white, fontSize: 15),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
