/// Web preview of the screens with sample state, for screenshots.
/// Build with: flutter build web -t tool/preview_main.dart
library;

import 'package:material_ui/material_ui.dart';
import 'package:quran/app.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/data/surahs.dart';
import 'package:quran/services/download_store.dart';
import 'package:quran/services/quran_player.dart';

class _PreviewDownloads extends DownloadStore {
  final saved = {'mishary-alafasy/1', 'mishary-alafasy/18', 'mishary-alafasy/36', 'maher-muaiqly/1'};
  @override
  bool isDownloaded(Reciter r, int s) => saved.contains('${r.slug}/$s');
  @override
  String? localPath(Reciter r, int s) => null;
  @override
  double? progress(Reciter r, int s) => r.slug == 'mishary-alafasy' && s == 2 ? 0.42 : null;
  @override
  int downloadedCount(Reciter r) => saved.where((k) => k.startsWith('${r.slug}/')).length;
  @override
  String? get lastError => null;
  @override
  Future<void> download(Reciter r, int s) async {}
  @override
  Future<void> downloadAll(Reciter r) async {}
  @override
  Future<void> cancel(Reciter r, int s) async {}
  @override
  Future<void> delete(Reciter r, int s) async {}
  @override
  Future<void> deleteAll(Reciter r) async {}
}

class _PreviewPlayer extends QuranPlayer {
  NowPlaying? _current = Uri.base.queryParameters.containsKey('playing')
      ? NowPlaying(reciters[1], surahs[17])
      : null;
  bool _playing = true;
  @override
  NowPlaying? get current => _current;
  @override
  bool get playing => _playing;
  @override
  Duration get position => const Duration(minutes: 7, seconds: 42);
  @override
  Duration? get duration => const Duration(minutes: 21, seconds: 5);
  @override
  Stream<Duration> get positionStream => Stream.value(position);
  @override
  String? get errorMessage => null;
  @override
  Future<void> playSurah(Reciter reciter, int surahNumber) async {
    _current = NowPlaying(reciter, surahs[surahNumber - 1]);
    _playing = true;
    notifyListeners();
  }

  @override
  Future<void> togglePlay() async {
    _playing = !_playing;
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> next() async {}
  @override
  Future<void> previous() async {}
}

void main() => runApp(QuranApp(player: _PreviewPlayer(), downloads: _PreviewDownloads()));
