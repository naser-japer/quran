import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app.dart';

import 'fakes.dart';

void main() {
  testWidgets('app starts and shows the Quran title', (tester) async {
    await tester.pumpWidget(QuranApp(player: FakePlayer(), downloads: FakeDownloads()));
    expect(find.text('القرآن الكريم'), findsWidgets);
  });
}
