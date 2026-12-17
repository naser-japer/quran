import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/services/download_store.dart';
import 'package:quran/services/quran_player.dart';

class FakeEngine implements AudioEngine {
  List<QueueItem> queue = [];
  final _index = StreamController<int?>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _errors = StreamController<Object>.broadcast();
  final _completed = StreamController<void>.broadcast();
  int setQueueCalls = 0;
  Duration? lastInitialPosition;
  Completer<void>? holdNextSetQueue;
  Object? failNextSetQueueWith;
  @override
  int? currentIndex;
  @override
  Duration position = Duration.zero;
  bool isPlaying = false;
  Duration? lastSeek;

  @override
  Stream<int?> get currentIndexStream => _index.stream;
  @override
  Stream<bool> get playingStream => _playing.stream;
  @override
  Stream<Duration> get positionStream => _position.stream;
  @override
  Stream<Duration?> get durationStream => _duration.stream;
  @override
  Stream<Object> get errorStream => _errors.stream;
  @override
  Stream<void> get completedStream => _completed.stream;

  void _setIndex(int i) {
    currentIndex = i;
    _index.add(i);
  }

  @override
  Future<void> setQueue(
    List<QueueItem> items, {
    required int initialIndex,
    Duration initialPosition = Duration.zero,
  }) async {
    setQueueCalls++;
    final hold = holdNextSetQueue;
    final failure = failNextSetQueueWith;
    holdNextSetQueue = null;
    failNextSetQueueWith = null;
    if (hold != null) await hold.future;
    if (failure != null) throw failure;
    queue = items;
    lastInitialPosition = initialPosition;
    position = initialPosition;
    _setIndex(initialIndex);
  }

  @override
  Future<void> play() async {
    isPlaying = true;
    _playing.add(true);
  }

  @override
  Future<void> pause() async {
    isPlaying = false;
    _playing.add(false);
  }

  @override
  Future<void> seek(Duration position, {int? index}) async {
    lastSeek = position;
    this.position = position;
    if (index != null) _setIndex(index);
  }

  void fail() => _errors.add(Exception('Connection failed'));
  void autoAdvance() => _setIndex(currentIndex! + 1);
  void complete() => _completed.add(null);
}

class FakeDownloads extends DownloadStore {
  final saved = <String>{};
  void changed() => notifyListeners();
  @override
  bool isDownloaded(Reciter r, int s) => saved.contains('${r.slug}/$s');
  @override
  String? localPath(Reciter r, int s) => isDownloaded(r, s) ? '/data/${r.slug}/$s.mp3' : null;
  @override
  double? progress(Reciter r, int s) => null;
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

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeEngine engine;
  late FakeDownloads downloads;
  late EngineQuranPlayer player;

  setUp(() {
    engine = FakeEngine();
    downloads = FakeDownloads();
    player = EngineQuranPlayer(engine: engine, downloads: downloads);
  });

  tearDown(() => player.dispose());

  test('playlist uses downloaded files and streams the rest', () {
    downloads.saved.add('mishary-alafasy/1');
    final uris = playlistUris(reciters[1], downloads);
    expect(uris.length, 114);
    expect(uris[0], Uri.file('/data/mishary-alafasy/1.mp3'));
    expect(uris[1].toString(), 'https://cdn.mp3quran.net/audio/mishary-alafasy/r1/002.mp3');
  });

  test('playing a surah queues all 114 for that reciter and starts at it', () async {
    await player.playSurah(reciters[2], 18);
    await settle();
    expect(engine.queue.length, 114);
    expect(engine.currentIndex, 17);
    expect(engine.isPlaying, isTrue);
    expect(engine.queue[17].title, 'الكهف');
    expect(engine.queue[17].artist, 'ماهر المعيقلي');
    expect(player.current!.surah.number, 18);
    expect(player.current!.reciter.slug, 'maher-muaiqly');
  });

  test('when one surah ends and the next starts, current follows', () async {
    await player.playSurah(reciters[0], 1);
    engine.autoAdvance();
    await settle();
    expect(player.current!.surah.number, 2);
  });

  test('choosing another reciter replaces the whole queue', () async {
    await player.playSurah(reciters[0], 5);
    await player.playSurah(reciters[3], 5);
    await settle();
    expect(engine.queue.every((q) => q.uri.toString().contains('yasser-dosari')), isTrue);
    expect(player.current!.reciter.slug, 'yasser-dosari');
  });

  test('next on the last surah stays there without error', () async {
    await player.playSurah(reciters[0], 114);
    await player.next();
    await settle();
    expect(engine.currentIndex, 113);
    expect(player.current!.surah.number, 114);
  });

  test('next moves to the following surah', () async {
    await player.playSurah(reciters[0], 3);
    await player.next();
    await settle();
    expect(player.current!.surah.number, 4);
  });

  test('previous on the first surah restarts it', () async {
    await player.playSurah(reciters[0], 1);
    engine.position = const Duration(seconds: 30);
    await player.previous();
    await settle();
    expect(engine.currentIndex, 0);
    expect(engine.lastSeek, Duration.zero);
  });

  test('previous early in a surah goes to the one before', () async {
    await player.playSurah(reciters[0], 10);
    engine.position = const Duration(seconds: 1);
    await player.previous();
    await settle();
    expect(player.current!.surah.number, 9);
  });

  test('a playback error shows the Arabic offline message', () async {
    await player.playSurah(reciters[0], 2);
    engine.fail();
    await settle();
    expect(player.errorMessage, offlineMessage);
    expect(offlineMessage, 'لا يوجد اتصال بالإنترنت، ولم يتم تحميل هذه السورة');
  });

  test('togglePlay pauses and resumes', () async {
    await player.playSurah(reciters[0], 2);
    await settle();
    expect(player.playing, isTrue);
    await player.togglePlay();
    await settle();
    expect(player.playing, isFalse);
    await player.togglePlay();
    await settle();
    expect(player.playing, isTrue);
  });

  test('after a playback error, play loads the surah again', () async {
    await player.playSurah(reciters[0], 2);
    await settle();
    engine.fail();
    await settle();
    expect(player.playing, isFalse);
    expect(engine.setQueueCalls, 1);
    await player.togglePlay();
    await settle();
    expect(engine.setQueueCalls, 2);
    expect(engine.currentIndex, 1);
    expect(player.playing, isTrue);
  });

  test('after a playback error, next loads the following surah', () async {
    await player.playSurah(reciters[0], 2);
    engine.fail();
    await settle();
    await player.next();
    await settle();
    expect(engine.setQueueCalls, 2);
    expect(player.current!.surah.number, 3);
    expect(player.playing, isTrue);
  });

  test('a broken downloaded file falls back to streaming without an error', () async {
    downloads.saved.add('mansour-salimi/3');
    await player.playSurah(reciters[0], 3);
    expect(engine.queue[2].uri.scheme, 'file');
    engine.fail();
    await settle();
    expect(engine.queue[2].uri.toString(), 'https://cdn.mp3quran.net/audio/mansour-salimi/r1/003.mp3');
    expect(engine.currentIndex, 2);
    expect(player.errorMessage, isNull);
    expect(player.playing, isTrue);
  });

  test('a load replaced by a newer one shows no error', () async {
    engine.holdNextSetQueue = Completer<void>();
    engine.failNextSetQueueWith = Exception('interrupted');
    final first = engine.holdNextSetQueue!;
    final slow = player.playSurah(reciters[0], 2);
    await player.playSurah(reciters[1], 5);
    first.complete();
    await slow;
    await settle();
    expect(player.errorMessage, isNull);
    expect(player.current!.reciter.slug, 'mishary-alafasy');
  });

  test('deleting a queued download switches that surah to streaming', () async {
    downloads.saved.addAll({'mansour-salimi/1', 'mansour-salimi/2'});
    await player.playSurah(reciters[0], 1);
    await settle();
    engine.position = const Duration(seconds: 30);
    downloads.saved.remove('mansour-salimi/2');
    downloads.changed();
    await settle();
    expect(engine.queue[1].uri.scheme, 'https');
    expect(engine.queue[0].uri.scheme, 'file');
    expect(engine.currentIndex, 0);
    expect(engine.lastInitialPosition, const Duration(seconds: 30));
    expect(engine.isPlaying, isTrue);
  });

  test('a new download does not interrupt playback', () async {
    await player.playSurah(reciters[0], 1);
    downloads.saved.add('mansour-salimi/2');
    downloads.changed();
    await settle();
    expect(engine.setQueueCalls, 1);
  });

  test('after the last surah ends, play starts it again', () async {
    await player.playSurah(reciters[0], 114);
    await settle();
    engine.complete();
    await settle();
    expect(player.playing, isFalse);
    await player.togglePlay();
    await settle();
    expect(engine.setQueueCalls, 2);
    expect(engine.currentIndex, 113);
    expect(player.playing, isTrue);
  });
}
