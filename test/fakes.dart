import 'package:quran/data/reciters.dart';
import 'package:quran/data/surahs.dart';
import 'package:quran/services/download_store.dart';
import 'package:quran/services/quran_player.dart';

class FakeDownloads extends DownloadStore {
  final saved = <String>{};
  final running = <String, double>{};
  final calls = <String>[];
  String? error;

  @override
  bool isDownloaded(Reciter r, int s) => saved.contains('${r.slug}/$s');
  @override
  String? localPath(Reciter r, int s) => isDownloaded(r, s) ? '/data/${r.slug}/$s.mp3' : null;
  @override
  double? progress(Reciter r, int s) => running['${r.slug}/$s'];
  @override
  int downloadedCount(Reciter r) => saved.where((k) => k.startsWith('${r.slug}/')).length;
  @override
  String? get lastError => error;
  @override
  Future<void> download(Reciter r, int s) async => calls.add('download ${r.slug}/$s');
  @override
  Future<void> downloadAll(Reciter r) async => calls.add('downloadAll ${r.slug}');
  @override
  Future<void> cancel(Reciter r, int s) async => calls.add('cancel ${r.slug}/$s');
  @override
  Future<void> delete(Reciter r, int s) async {
    calls.add('delete ${r.slug}/$s');
    saved.remove('${r.slug}/$s');
    notifyListeners();
  }

  @override
  Future<void> deleteAll(Reciter r) async {
    calls.add('deleteAll ${r.slug}');
    saved.removeWhere((k) => k.startsWith('${r.slug}/'));
    notifyListeners();
  }
}

class FakePlayer extends QuranPlayer {
  final calls = <String>[];
  NowPlaying? _current;
  bool _playing = false;
  String? _error;

  @override
  NowPlaying? get current => _current;
  @override
  bool get playing => _playing;
  @override
  Duration get position => const Duration(seconds: 65);
  @override
  Duration? get duration => const Duration(minutes: 10);
  @override
  Stream<Duration> get positionStream => Stream.value(const Duration(seconds: 65));
  @override
  String? get errorMessage => _error;

  void failWith(String message) {
    _error = message;
    notifyListeners();
  }

  @override
  Future<void> playSurah(Reciter reciter, int surahNumber) async {
    calls.add('play ${reciter.slug}/$surahNumber');
    _current = NowPlaying(reciter, surahs[surahNumber - 1]);
    _playing = true;
    notifyListeners();
  }

  @override
  Future<void> togglePlay() async {
    calls.add('toggle');
    _playing = !_playing;
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async => calls.add('seek');
  @override
  Future<void> next() async => calls.add('next');
  @override
  Future<void> previous() async => calls.add('previous');
}
