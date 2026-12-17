import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app.dart';

void main() {
  testWidgets('app starts and shows the Quran title', (tester) async {
    await tester.pumpWidget(const QuranApp());
    expect(find.text('القرآن الكريم'), findsWidgets);
  });
}
