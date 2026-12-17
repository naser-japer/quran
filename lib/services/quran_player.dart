/// Plays a reciter's surahs, in the background and on the lock screen.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/reciters.dart';
import '../data/surahs.dart';
import 'download_store.dart';

const offlineMessage = 'لا يوجد اتصال بالإنترنت، ولم يتم تحميل هذه السورة';

@immutable
class NowPlaying {
  const NowPlaying(this.reciter, this.surah);

  final Reciter reciter;
  final Surah surah;
}

/// One entry in the play queue, with what the lock screen shows.
@immutable
class QueueItem {
  const QueueItem({required this.id, required this.uri, required this.title, required this.artist});

  final String id;
  final Uri uri;
  final String title;
  final String artist;
}

/// The audio engine underneath. The real one wraps just_audio; tests use a
/// fake.
abstract interface class AudioEngine {
  Stream<int?> get currentIndexStream;
  Stream<bool> get playingStream;
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<Object> get errorStream;
  int? get currentIndex;
  Duration get position;

  Future<void> setQueue(List<QueueItem> items, {required int initialIndex});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position, {int? index});
}

/// Where each of [reciter]'s 114 surahs plays from: the saved file when
/// downloaded, otherwise the internet.
List<Uri> playlistUris(Reciter reciter, DownloadStore downloads) => [
      for (var n = 1; n <= 114; n++)
        switch (downloads.localPath(reciter, n)) {
          final String path => Uri.file(path),
          null => reciter.surahUrl(n),
        },
    ];

abstract class QuranPlayer extends ChangeNotifier {
  NowPlaying? get current;
  bool get playing;
  Duration get position;
  Duration? get duration;
  Stream<Duration> get positionStream;

  /// Arabic message about the last playback problem, cleared on next play.
  String? get errorMessage;

  Future<void> playSurah(Reciter reciter, int surahNumber);
  Future<void> togglePlay();
  Future<void> seek(Duration position);
  Future<void> next();
  Future<void> previous();
}

class EngineQuranPlayer extends QuranPlayer {
  EngineQuranPlayer({required this.engine, required this.downloads}) {
    _subscriptions.addAll([
      engine.currentIndexStream.listen((index) {
        final reciter = _reciter;
        if (reciter == null || index == null || index < 0 || index >= surahs.length) return;
        _current = NowPlaying(reciter, surahs[index]);
        notifyListeners();
      }),
      engine.playingStream.listen((value) {
        _playing = value;
        notifyListeners();
      }),
      engine.durationStream.listen((value) {
        _duration = value;
        notifyListeners();
      }),
      engine.errorStream.listen((_) {
        _errorMessage = offlineMessage;
        notifyListeners();
      }),
    ]);
  }

  final AudioEngine engine;
  final DownloadStore downloads;
  final _subscriptions = <StreamSubscription<Object?>>[];

  Reciter? _reciter;
  NowPlaying? _current;
  bool _playing = false;
  Duration? _duration;
  String? _errorMessage;

  @override
  NowPlaying? get current => _current;
  @override
  bool get playing => _playing;
  @override
  Duration get position => engine.position;
  @override
  Duration? get duration => _duration;
  @override
  Stream<Duration> get positionStream => engine.positionStream;
  @override
  String? get errorMessage => _errorMessage;

  @override
  Future<void> playSurah(Reciter reciter, int surahNumber) async {
    RangeError.checkValueInInterval(surahNumber, 1, 114, 'surahNumber');
    _reciter = reciter;
    _errorMessage = null;
    _current = NowPlaying(reciter, surahs[surahNumber - 1]);
    notifyListeners();
    final uris = playlistUris(reciter, downloads);
    final items = [
      for (var i = 0; i < 114; i++)
        QueueItem(
          id: '${reciter.slug}/${i + 1}',
          uri: uris[i],
          title: surahs[i].name,
          artist: reciter.name,
        ),
    ];
    try {
      await engine.setQueue(items, initialIndex: surahNumber - 1);
      await engine.play();
    } catch (_) {
      _errorMessage = offlineMessage;
      notifyListeners();
    }
  }

  @override
  Future<void> togglePlay() => _playing ? engine.pause() : engine.play();

  @override
  Future<void> seek(Duration position) => engine.seek(position);

  @override
  Future<void> next() async {
    final index = engine.currentIndex;
    if (index == null || index >= 113) return;
    await engine.seek(Duration.zero, index: index + 1);
  }

  @override
  Future<void> previous() async {
    final index = engine.currentIndex;
    if (index == null) return;
    // Like music players: a few seconds in, "previous" restarts the surah.
    if (index == 0 || engine.position > const Duration(seconds: 3)) {
      await engine.seek(Duration.zero, index: index);
    } else {
      await engine.seek(Duration.zero, index: index - 1);
    }
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
