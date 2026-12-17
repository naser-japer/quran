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

  /// Fires when the last item in the queue has finished playing.
  Stream<void> get completedStream;
  int? get currentIndex;
  Duration get position;

  Future<void> setQueue(
    List<QueueItem> items, {
    required int initialIndex,
    Duration initialPosition = Duration.zero,
  });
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
      engine.errorStream.listen((_) => _onPlaybackError()),
      engine.completedStream.listen((_) => _stopAndWaitForReload()),
    ]);
    downloads.addListener(_onDownloadsChanged);
  }

  final AudioEngine engine;
  final DownloadStore downloads;
  final _subscriptions = <StreamSubscription<Object?>>[];

  Reciter? _reciter;
  List<Uri> _queueUris = const [];
  NowPlaying? _current;
  bool _playing = false;
  Duration? _duration;
  String? _errorMessage;

  /// Set when the engine has stopped (error or end of the queue) and must be
  /// given the queue again before it can play.
  bool _needsReload = false;

  /// Increases with every new load, so a slower, older load that fails
  /// afterwards is recognised as replaced and ignored.
  int _loadGeneration = 0;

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
    _duration = null;
    _current = NowPlaying(reciter, surahs[surahNumber - 1]);
    notifyListeners();
    await _load(playlistUris(reciter, downloads), index: surahNumber - 1, play: true);
  }

  Future<void> _load(List<Uri> uris, {required int index, Duration position = Duration.zero, required bool play}) async {
    final reciter = _reciter!;
    final generation = ++_loadGeneration;
    _queueUris = uris;
    _needsReload = false;
    final items = [
      for (var i = 0; i < 114; i++)
        QueueItem(id: '${reciter.slug}/${i + 1}', uri: uris[i], title: surahs[i].name, artist: reciter.name),
    ];
    try {
      await engine.setQueue(items, initialIndex: index, initialPosition: position);
      if (play && generation == _loadGeneration) await engine.play();
    } catch (_) {
      if (generation != _loadGeneration) return; // replaced by a newer load
      _errorMessage = offlineMessage;
      _needsReload = true;
      notifyListeners();
    }
  }

  void _onPlaybackError() {
    final reciter = _reciter;
    final index = engine.currentIndex;
    if (reciter != null && index != null && index < _queueUris.length && _queueUris[index].scheme == 'file') {
      // The saved file is missing or damaged: play this surah from the
      // internet instead.
      final uris = [..._queueUris]..[index] = reciter.surahUrl(index + 1);
      _load(uris, index: index, position: engine.position, play: true);
      return;
    }
    _errorMessage = offlineMessage;
    _stopAndWaitForReload();
  }

  void _stopAndWaitForReload() {
    _needsReload = true;
    _playing = false;
    engine.pause();
    notifyListeners();
  }

  /// When a saved surah of the playing reciter is deleted, swap it for its
  /// internet address so the queue never points at a missing file.
  void _onDownloadsChanged() {
    final reciter = _reciter;
    final index = engine.currentIndex;
    if (reciter == null || index == null || _queueUris.isEmpty) return;
    var stale = false;
    for (var i = 0; i < _queueUris.length; i++) {
      if (_queueUris[i].scheme == 'file' && downloads.localPath(reciter, i + 1) == null) stale = true;
    }
    if (!stale) return;
    final uris = [
      for (var i = 0; i < _queueUris.length; i++)
        _queueUris[i].scheme == 'file' && downloads.localPath(reciter, i + 1) == null
            ? reciter.surahUrl(i + 1)
            : _queueUris[i],
    ];
    _load(uris, index: index, position: engine.position, play: _playing);
  }

  Future<void> _reloadAt(int surahNumber) async {
    final reciter = _reciter;
    if (reciter == null) return;
    await playSurah(reciter, surahNumber);
  }

  @override
  Future<void> togglePlay() async {
    if (_needsReload) {
      final now = _current;
      if (now != null) await _reloadAt(now.surah.number);
      return;
    }
    await (_playing ? engine.pause() : engine.play());
  }

  @override
  Future<void> seek(Duration position) => engine.seek(position);

  @override
  Future<void> next() async {
    final index = engine.currentIndex;
    if (index == null || index >= 113) return;
    if (_needsReload) return _reloadAt(index + 2);
    await engine.seek(Duration.zero, index: index + 1);
  }

  @override
  Future<void> previous() async {
    final index = engine.currentIndex;
    if (index == null) return;
    // Like music players: a few seconds in, "previous" restarts the surah.
    final target = index == 0 || engine.position > const Duration(seconds: 3) ? index : index - 1;
    if (_needsReload) return _reloadAt(target + 1);
    await engine.seek(Duration.zero, index: target);
  }

  @override
  void dispose() {
    downloads.removeListener(_onDownloadsChanged);
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
