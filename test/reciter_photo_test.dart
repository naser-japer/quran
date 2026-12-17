import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/widgets/ornaments.dart';
import 'package:quran/widgets/reciter_photo.dart';

void main() {
  Future<void> pump(WidgetTester tester, Reciter reciter) => tester.pumpWidget(MaterialApp(
        home: Center(child: ReciterPhoto(reciter: reciter, width: 120, height: 150)),
      ));

  testWidgets('a reciter without a photo shows their name inside the frame', (tester) async {
    const noPhoto = Reciter(slug: 'test', name: 'قارئ جديد', photoAsset: null, approxTotalBytes: 0);
    await pump(tester, noPhoto);
    expect(find.byKey(const Key('photo-fallback')), findsOneWidget);
    expect(find.descendant(of: find.byType(OrnamentalFrame), matching: find.text(noPhoto.name)), findsOneWidget);
  });

  testWidgets('a reciter with a photo shows the image inside the frame', (tester) async {
    await pump(tester, reciters.first);
    expect(find.descendant(of: find.byType(OrnamentalFrame), matching: find.byType(Image)), findsOneWidget);
    expect(find.byKey(const Key('photo-fallback')), findsNothing);
  });
}
