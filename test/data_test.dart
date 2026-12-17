import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/data/surahs.dart';

void main() {
  group('surahs', () {
    test('there are 114 surahs numbered 1 to 114 in order', () {
      expect(surahs.length, 114);
      for (var i = 0; i < surahs.length; i++) {
        expect(surahs[i].number, i + 1);
      }
    });

    test('ayah counts add up to 6236', () {
      expect(surahs.fold<int>(0, (sum, s) => sum + s.ayahCount), 6236);
    });

    test('known surahs have the right name, type and ayah count', () {
      expect(surahs[0].name, 'الفاتحة');
      expect(surahs[0].ayahCount, 7);
      expect(surahs[0].isMakki, isTrue);
      expect(surahs[1].name, 'البقرة');
      expect(surahs[1].ayahCount, 286);
      expect(surahs[1].isMakki, isFalse);
      expect(surahs[17].name, 'الكهف');
      expect(surahs[17].ayahCount, 110);
      expect(surahs[113].name, 'الناس');
      expect(surahs[113].ayahCount, 6);
    });
  });

  group('reciters', () {
    test('the six reciters, in order', () {
      expect(reciters.map((r) => r.slug), [
        'mansour-salimi',
        'mishary-alafasy',
        'maher-muaiqly',
        'yasser-dosari',
        'muhammad-luhaidan',
        'ahmad-nufais',
      ]);
      expect(reciters.last.name, 'أحمد النفيس');
      expect(reciters.last.photoAsset, 'assets/reciters/ahmad-nufais.jpg');
    });

    test('surah URLs point at the mp3quran CDN with 3-digit numbers', () {
      expect(
        reciters.first.surahUrl(1).toString(),
        'https://cdn.mp3quran.net/audio/mansour-salimi/r1/001.mp3',
      );
      expect(
        reciters[1].surahUrl(114).toString(),
        'https://cdn.mp3quran.net/audio/mishary-alafasy/r1/114.mp3',
      );
    });

    test('surah numbers outside 1..114 are rejected', () {
      expect(() => reciters.first.surahUrl(0), throwsRangeError);
      expect(() => reciters.first.surahUrl(115), throwsRangeError);
    });
  });
}
