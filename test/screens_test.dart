import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/services/quran_player.dart';
import 'package:quran/widgets/surah_tile.dart';

import 'fakes.dart';

void main() {
  late FakePlayer player;
  late FakeDownloads downloads;

  setUp(() {
    player = FakePlayer();
    downloads = FakeDownloads();
  });

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QuranApp(player: player, downloads: downloads));
    await tester.pumpAndSettle();
  }

  Future<void> openReciter(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('home lists all six reciters, right to left', (tester) async {
    await start(tester);
    for (final r in reciters) {
      // al-Nafis has no photo yet, so his name also appears inside the frame.
      expect(find.text(r.name), findsWidgets);
    }
    final context = tester.element(find.text(reciters.first.name));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('home shows how many surahs a reciter has downloaded', (tester) async {
    downloads.saved.addAll({'maher-muaiqly/1', 'maher-muaiqly/2'});
    await start(tester);
    expect(find.text('المحمّل: سورتان'), findsOneWidget);
  });

  testWidgets('a reciter opens a list of all 114 surahs', (tester) async {
    await start(tester);
    await openReciter(tester, 'مشاري العفاسي');
    expect(find.text('مشاري العفاسي'), findsWidgets);
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('مكية · ٧ آيات'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الناس'), 400, scrollable: find.byType(Scrollable).last);
    expect(find.text('الناس'), findsOneWidget);
  });

  testWidgets('searching narrows the list', (tester) async {
    await start(tester);
    await openReciter(tester, 'مشاري العفاسي');
    await tester.enterText(find.byType(TextField), 'الكهف');
    await tester.pumpAndSettle();
    expect(find.byType(SurahTile), findsOneWidget);
    expect(find.descendant(of: find.byType(SurahTile), matching: find.text('الكهف')), findsOneWidget);
    expect(find.text('مكية · ١١٠ آية'), findsOneWidget);
    expect(find.text('الفاتحة'), findsNothing);
  });

  testWidgets('tapping a surah plays it with that reciter and opens the player', (tester) async {
    await start(tester);
    await openReciter(tester, 'ماهر المعيقلي');
    await tester.tap(find.text('البقرة'));
    await tester.pumpAndSettle();
    expect(player.calls, ['play maher-muaiqly/2']);
    expect(find.byKey(const Key('player-screen')), findsOneWidget);
    expect(find.text('البقرة'), findsWidgets);
    expect(find.text('١:٠٥'), findsOneWidget);
  });

  testWidgets('the mini player appears while something is playing', (tester) async {
    await start(tester);
    expect(find.byKey(const Key('mini-player')), findsNothing);
    await player.playSurah(reciters[3], 36);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mini-player')), findsOneWidget);
    expect(find.text('يس'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mini-player-toggle')));
    await tester.pump();
    expect(player.calls.last, 'toggle');
  });

  testWidgets('player buttons call next, previous and play/pause', (tester) async {
    await start(tester);
    await openReciter(tester, 'ماهر المعيقلي');
    await tester.tap(find.text('البقرة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('player-next')));
    await tester.tap(find.byKey(const Key('player-previous')));
    await tester.tap(find.byKey(const Key('player-toggle')));
    await tester.pump();
    expect(player.calls.skip(1), ['next', 'previous', 'toggle']);
  });

  testWidgets('download all shows the size before starting', (tester) async {
    await start(tester);
    await openReciter(tester, 'مشاري العفاسي');
    await tester.tap(find.text('تحميل الكل'));
    await tester.pumpAndSettle();
    expect(find.textContaining('١٫٧ جيجابايت'), findsOneWidget);
    await tester.tap(find.text('تحميل'));
    await tester.pumpAndSettle();
    expect(downloads.calls, ['downloadAll mishary-alafasy']);
  });

  testWidgets('a surah can be downloaded from its row', (tester) async {
    await start(tester);
    await openReciter(tester, 'مشاري العفاسي');
    await tester.tap(find.byKey(const Key('download-1')));
    await tester.pump();
    expect(downloads.calls, ['download mishary-alafasy/1']);
  });

  testWidgets('downloaded surahs are marked and can be deleted', (tester) async {
    downloads.saved.add('mishary-alafasy/1');
    await start(tester);
    await openReciter(tester, 'مشاري العفاسي');
    expect(find.byKey(const Key('downloaded-1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('downloaded-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(downloads.calls, ['delete mishary-alafasy/1']);
  });

  testWidgets('playback problems are shown in Arabic', (tester) async {
    await start(tester);
    await player.playSurah(reciters[0], 2);
    player.failWith(offlineMessage);
    await tester.pumpAndSettle();
    expect(find.text(offlineMessage), findsOneWidget);
  });
}
