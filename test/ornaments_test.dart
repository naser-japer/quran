import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/theme/app_theme.dart';
import 'package:quran/widgets/ornaments.dart';

Widget _host(Widget child) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('theme uses Tajawal on a cream background with the green palette', () {
    final theme = buildAppTheme();
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Tajawal');
    expect(theme.scaffoldBackgroundColor, AppColors.cream);
    expect(theme.colorScheme.primary, AppColors.green);
  });

  testWidgets('EightPointStar shows its child', (tester) async {
    await tester.pumpWidget(_host(const EightPointStar(child: Text('١٨'))));
    expect(find.text('١٨'), findsOneWidget);
  });

  testWidgets('ornaments paint at normal and zero sizes', (tester) async {
    await tester.pumpWidget(_host(const Column(children: [
      GeometricBand(height: 24),
      SizedBox(width: 0, height: 0, child: GeometricBand(height: 0)),
      SizedBox(width: 200, height: 200, child: PatternBackground(child: SizedBox.expand())),
      OrnamentalFrame(child: SizedBox(width: 80, height: 100)),
      EightPointStar(size: 0, child: SizedBox()),
    ])));
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
