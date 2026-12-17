/// [AudioEngine] backed by just_audio, with lock-screen and notification
/// controls from just_audio_background.
library;

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'quran_player.dart';

AudioSource toAudioSource(QueueItem item) => AudioSource.uri(
      item.uri,
      tag: MediaItem(
        id: item.id,
        title: item.title,
        artist: item.artist,
        album: 'القرآن الكريم',
      ),
    );

class JustAudioEngine implements AudioEngine {
  JustAudioEngine._(this._player);

  final AudioPlayer _player;

  /// Must run once before the app starts.
  static Future<JustAudioEngine> create() async {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.naserjaper.quran.audio',
      androidNotificationChannelName: 'تلاوة القرآن',
      androidNotificationOngoing: true,
    );
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    return JustAudioEngine._(AudioPlayer());
  }

  @override
  Stream<int?> get currentIndexStream => _player.currentIndexStream;
  @override
  Stream<bool> get playingStream => _player.playingStream;
  @override
  Stream<Duration> get positionStream => _player.positionStream;
  @override
  Stream<Duration?> get durationStream => _player.durationStream;
  @override
  Stream<Object> get errorStream => _player.errorStream;
  @override
  Stream<void> get completedStream =>
      _player.processingStateStream.where((s) => s == ProcessingState.completed);
  @override
  int? get currentIndex => _player.currentIndex;
  @override
  Duration get position => _player.position;

  @override
  Future<void> setQueue(
    List<QueueItem> items, {
    required int initialIndex,
    Duration initialPosition = Duration.zero,
  }) async {
    try {
      await _player.setAudioSources(
        items.map(toAudioSource).toList(),
        initialIndex: initialIndex,
        initialPosition: initialPosition,
      );
    } on PlayerInterruptedException {
      // A newer queue replaced this one before it finished loading.
    }
  }

  @override
  Future<void> play() async {
    // play() completes only when playback stops, so don't wait for it.
    _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position, {int? index}) => _player.seek(position, index: index);
}
