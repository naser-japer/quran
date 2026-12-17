import 'package:flutter_test/flutter_test.dart';
import 'package:quran/util/arabic.dart';

void main() {
  test('digits are shown as Eastern Arabic numerals', () {
    expect(toArabicDigits(114), '١١٤');
    expect(toArabicDigits(0), '٠');
  });

  group('searchSurahs', () {
    test('empty query returns all surahs', () {
      expect(searchSurahs('').length, 114);
      expect(searchSurahs('   ').length, 114);
    });

    test('finds a surah with or without "ال"', () {
      expect(searchSurahs('بقرة').first.number, 2);
      expect(searchSurahs('البقرة').first.number, 2);
    });

    test('ignores hamza differences on alef', () {
      expect(searchSurahs('الاسراء').first.number, 17);
      expect(searchSurahs('الإسراء').first.number, 17);
    });

    test('ignores hamza on waw and ya, and a leading «سورة»', () {
      expect(searchSurahs('المومنون').first.number, 23);
      expect(searchSurahs('المايده').first.number, 5);
      expect(searchSurahs('سورة البقرة').first.number, 2);
    });

    test('finds by number in Western or Arabic digits', () {
      expect(searchSurahs('18').single.number, 18);
      expect(searchSurahs('١٨').single.number, 18);
    });

    test('no match returns an empty list', () {
      expect(searchSurahs('xyz'), isEmpty);
    });
  });

  group('formatBytesArabic', () {
    test('gigabytes with one decimal', () {
      expect(formatBytesArabic(1720000000), '١٫٧ جيجابايت');
    });
    test('megabytes as whole numbers', () {
      expect(formatBytesArabic(268523645), '٢٦٩ ميجابايت');
    });
  });

  test('durations are shown as m:ss or h:mm:ss in Arabic digits', () {
    expect(formatDurationArabic(const Duration(seconds: 65)), '١:٠٥');
    expect(formatDurationArabic(const Duration(hours: 2, minutes: 3, seconds: 4)), '٢:٠٣:٠٤');
  });

  test('surah counts follow Arabic number agreement', () {
    expect(surahCountArabic(1), 'سورة واحدة');
    expect(surahCountArabic(2), 'سورتان');
    expect(surahCountArabic(3), '٣ سور');
    expect(surahCountArabic(10), '١٠ سور');
    expect(surahCountArabic(11), '١١ سورة');
    expect(surahCountArabic(114), '١١٤ سورة');
  });
}
