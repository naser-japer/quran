/// The reciters offered in the app and where their audio lives.
library;

/// Every surah recording is served from here. Change this one value to move
/// the app to a different audio host (for example smaller self-hosted files).
const String audioHost = 'https://cdn.mp3quran.net/audio/';

class Reciter {
  const Reciter({
    required this.slug,
    required this.name,
    required this.photoAsset,
    required this.approxTotalBytes,
  });

  /// Folder name on the audio host, e.g. `mishary-alafasy`.
  final String slug;

  /// Arabic display name.
  final String name;

  /// Photo in `assets/reciters/`, or null to show the name in a frame instead.
  final String? photoAsset;

  /// Size of all 114 surahs together, measured on 2026-12-16.
  final int approxTotalBytes;

  /// Address of one surah's recording (Hafs 'an 'Asim, murattal).
  Uri surahUrl(int surahNumber) {
    RangeError.checkValueInInterval(surahNumber, 1, 114, 'surahNumber');
    final file = surahNumber.toString().padLeft(3, '0');
    return Uri.parse('$audioHost$slug/r1/$file.mp3');
  }
}

const List<Reciter> reciters = [
  Reciter(
    slug: 'mansour-salimi',
    name: 'منصور السالمي',
    photoAsset: 'assets/reciters/mansour-salimi.jpg',
    approxTotalBytes: 3390000000,
  ),
  Reciter(
    slug: 'mishary-alafasy',
    name: 'مشاري العفاسي',
    photoAsset: 'assets/reciters/mishary-alafasy.jpg',
    approxTotalBytes: 1720000000,
  ),
  Reciter(
    slug: 'maher-muaiqly',
    name: 'ماهر المعيقلي',
    photoAsset: 'assets/reciters/maher-muaiqly.png',
    approxTotalBytes: 710000000,
  ),
  Reciter(
    slug: 'yasser-dosari',
    name: 'ياسر الدوسري',
    photoAsset: 'assets/reciters/yasser-dosari.png',
    approxTotalBytes: 1440000000,
  ),
  Reciter(
    slug: 'muhammad-luhaidan',
    name: 'محمد اللحيدان',
    photoAsset: 'assets/reciters/muhammad-luhaidan.jpg',
    approxTotalBytes: 1460000000,
  ),
  Reciter(
    slug: 'ahmad-nufais',
    name: 'أحمد النفيس',
    photoAsset: 'assets/reciters/ahmad-nufais.jpg',
    approxTotalBytes: 1990000000,
  ),
];
