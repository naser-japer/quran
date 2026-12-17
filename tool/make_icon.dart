// Draws the launcher icon. Run: flutter test tool/make_icon.dart
// Writes assets/icon/icon.png (full icon) and assets/icon/foreground.png
// (Android adaptive-icon foreground, with safe-zone padding).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/theme/app_theme.dart';
import 'package:quran/widgets/ornaments.dart';

Future<void> _loadAmiri() async {
  final loader = FontLoader(AppFonts.calligraphy)
    ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/amiri/Amiri-Bold.ttf').readAsBytesSync())));
  await loader.load();
}

Future<void> _draw(String path, {required bool background, required double scale}) async {
  const size = 1024.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const center = Offset(size / 2, size / 2);
  if (background) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()
        ..shader = ui.Gradient.radial(center, size * 0.7, [AppColors.green, AppColors.greenDark]),
    );
  }
  final r = size * 0.42 * scale;
  final star = eightPointStarPath(center, r);
  canvas.drawPath(star, Paint()..color = AppColors.greenDark.withValues(alpha: background ? 0.55 : 1));
  canvas.drawPath(
    star,
    Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.028 * scale,
  );
  canvas.drawCircle(
    center,
    r * 0.66,
    Paint()
      ..color = AppColors.goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.012 * scale,
  );
  final text = TextPainter(
    text: TextSpan(
      text: 'ق',
      style: TextStyle(
        fontFamily: AppFonts.calligraphy,
        fontWeight: FontWeight.w700,
        fontSize: size * 0.46 * scale,
        color: AppColors.goldLight,
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
  text.paint(canvas, center - Offset(text.width / 2, text.height * 0.56));
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render app icon', (tester) async {
    await tester.runAsync(() async {
      await _loadAmiri();
      await _draw('assets/icon/icon.png', background: true, scale: 1);
      await _draw('assets/icon/foreground.png', background: false, scale: 0.62);
    });
  });
}
