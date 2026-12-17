import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/reciters.dart';
import 'package:quran/services/download_store.dart';

/// Records requested downloads; the test decides how each one ends.
class FakeDownloader implements AudioDownloader {
  final events = StreamController<DownloadEvent>.broadcast();
  final started = <String, String>{}; // taskId -> file path
  final canceled = <String>[];
  final titles = <String, String>{};

  @override
  Stream<DownloadEvent> get updates => events.stream;

  @override
  Future<void> start({
    required String taskId,
    required Uri url,
    required String filePath,
    required String title,
  }) async {
    started[taskId] = filePath;
    titles[taskId] = title;
  }

  @override
  Future<void> cancel(String taskId) async => canceled.add(taskId);

  /// Simulates the library: the file appears only when the download completes.
  Future<void> finish(String taskId, {required bool success}) async {
    if (success) {
      final file = File(started[taskId]!);
      await file.parent.create(recursive: true);
      await file.writeAsString('audio');
    }
    events.add(DownloadEvent(taskId, success ? DownloadState.complete : DownloadState.failed));
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  final alafasy = reciters[1];
  late Directory root;
  late FakeDownloader downloader;
  late FileDownloadStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('quran_test');
    downloader = FakeDownloader();
    store = FileDownloadStore(root: root, downloader: downloader);
    await store.init();
  });

  tearDown(() async {
    store.dispose();
    await root.delete(recursive: true);
  });

  test('files are stored as audio/<reciter>/<NNN>.mp3', () {
    expect(relativeAudioPath(alafasy, 7), 'audio/mishary-alafasy/007.mp3');
  });

  test('a completed download is marked downloaded and has a local path', () async {
    await store.download(alafasy, 1);
    expect(store.progress(alafasy, 1), 0);
    await downloader.finish('mishary-alafasy/1', success: true);
    expect(store.isDownloaded(alafasy, 1), isTrue);
    expect(store.progress(alafasy, 1), isNull);
    expect(File(store.localPath(alafasy, 1)!).existsSync(), isTrue);
    expect(store.downloadedCount(alafasy), 1);
  });

  test('the notification title names the surah and the reciter', () async {
    await store.download(alafasy, 18);
    expect(downloader.titles['mishary-alafasy/18'], 'الكهف — مشاري العفاسي');
  });

  test('a failed download is not marked downloaded', () async {
    await store.download(alafasy, 2);
    await downloader.finish('mishary-alafasy/2', success: false);
    expect(store.isDownloaded(alafasy, 2), isFalse);
    expect(store.localPath(alafasy, 2), isNull);
    expect(store.progress(alafasy, 2), isNull);
    expect(store.lastError, isNotNull);
  });

  test('progress updates are reported while downloading', () async {
    await store.download(alafasy, 3);
    downloader.events.add(const DownloadEvent('mishary-alafasy/3', DownloadState.running, progress: 0.4));
    await Future<void>.delayed(Duration.zero);
    expect(store.progress(alafasy, 3), closeTo(0.4, 1e-9));
  });

  test('downloadAll queues every surah not yet downloaded', () async {
    await store.download(alafasy, 1);
    await downloader.finish('mishary-alafasy/1', success: true);
    downloader.started.clear();
    await store.downloadAll(alafasy);
    expect(downloader.started.length, 113);
    expect(downloader.started.containsKey('mishary-alafasy/1'), isFalse);
  });

  test('cancel stops a running download', () async {
    await store.download(alafasy, 5);
    await store.cancel(alafasy, 5);
    expect(downloader.canceled, ['mishary-alafasy/5']);
    expect(store.progress(alafasy, 5), isNull);
  });

  test('delete and deleteAll remove files', () async {
    for (final n in [1, 2]) {
      await store.download(alafasy, n);
      await downloader.finish('mishary-alafasy/$n', success: true);
    }
    await store.delete(alafasy, 1);
    expect(store.isDownloaded(alafasy, 1), isFalse);
    expect(store.isDownloaded(alafasy, 2), isTrue);
    await store.deleteAll(alafasy);
    expect(store.downloadedCount(alafasy), 0);
    expect(Directory('${root.path}/audio/mishary-alafasy').existsSync(), isFalse);
  });

  test('init finds files downloaded earlier and ignores anything else', () async {
    final dir = Directory('${root.path}/audio/maher-muaiqly')..createSync(recursive: true);
    File('${dir.path}/001.mp3').writeAsStringSync('x');
    File('${dir.path}/002.mp3.tmp').writeAsStringSync('x');
    final fresh = FileDownloadStore(root: root, downloader: FakeDownloader());
    await fresh.init();
    expect(fresh.isDownloaded(reciters[2], 1), isTrue);
    expect(fresh.isDownloaded(reciters[2], 2), isFalse);
    fresh.dispose();
  });
}
