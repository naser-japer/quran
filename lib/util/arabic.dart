/// Small helpers for showing Arabic text and numbers.
library;

import '../data/surahs.dart';

const _easternDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// 114 → «١١٤».
String toArabicDigits(Object value) =>
    value.toString().replaceAllMapped(RegExp('[0-9]'), (m) => _easternDigits[int.parse(m[0]!)]);

/// «١٨» → «18», leaves other characters alone.
String _toWesternDigits(String s) {
  var out = s;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(_easternDigits[i], '$i');
  }
  return out;
}

/// Makes Arabic text comparable for search: removes harakat and tatweel,
/// unifies alef/ya/ta marbuta forms, drops a leading «ال» and spaces.
String normalizeArabic(String s) {
  var t = s.trim().replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '');
  t = t
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ء', '')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  t = t.replaceAll(' ', '');
  if (t.startsWith('سوره') && t.length > 4) t = t.substring(4);
  if (t.startsWith('ال')) t = t.substring(2);
  return t;
}

/// Surahs matching [query] by name (forgiving spelling) or by number.
List<Surah> searchSurahs(String query) {
  final q = _toWesternDigits(query.trim());
  if (q.isEmpty) return surahs;
  final number = int.tryParse(q);
  if (number != null) return surahs.where((s) => s.number == number).toList();
  final needle = normalizeArabic(q);
  if (needle.isEmpty) return surahs;
  return surahs.where((s) => normalizeArabic(s.name).contains(needle)).toList();
}

/// 1720000000 → «١٫٧ جيجابايت», 268523645 → «٢٦٩ ميجابايت».
String formatBytesArabic(int bytes) {
  if (bytes >= 1000000000) {
    final gb = (bytes / 1000000000).toStringAsFixed(1).replaceAll('.', '٫');
    return '${toArabicDigits(gb)} جيجابايت';
  }
  final mb = (bytes / 1000000).round();
  return '${toArabicDigits(mb)} ميجابايت';
}

/// 65 s → «١:٠٥», 2 h 3 min 4 s → «٢:٠٣:٠٤».
String formatDurationArabic(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  final text = h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
  return toArabicDigits(text);
}

/// 1 → «سورة واحدة», 2 → «سورتان», 3–10 → «٣ سور», 11+ → «١١ سورة».
String surahCountArabic(int n) => switch (n) {
      1 => 'سورة واحدة',
      2 => 'سورتان',
      >= 3 && <= 10 => '${toArabicDigits(n)} سور',
      _ => '${toArabicDigits(n)} سورة',
    };
