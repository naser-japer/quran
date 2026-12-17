/// Keeps track of which surahs are saved on the phone for offline listening.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/reciters.dart';
import '../data/surahs.dart';

enum DownloadState { running, complete, failed, canceled }

/// A progress or status change for one download, identified by its task id.
@immutable
class DownloadEvent {
  const DownloadEvent(this.taskId, this.state, {this.progress});

  final String taskId;
  final DownloadState state;

  /// 0.0 – 1.0 while running.
  final double? progress;
}

/// The part that actually moves bytes. The real one wraps
/// `background_downloader`; tests use a fake.
///
/// Contract: the file at `filePath` only appears once the download is
/// complete, so a half-finished download never looks like a saved surah.
abstract interface class AudioDownloader {
  Stream<DownloadEvent> get updates;

  Future<void> start({
    required String taskId,
    required Uri url,
    required String filePath,
    required String title,
  });

  Future<void> cancel(String taskId);
}

/// `audio/<reciter>/<NNN>.mp3`, relative to the app's documents folder.
String relativeAudioPath(Reciter reciter, int surah) =>
    'audio/${reciter.slug}/${surah.toString().padLeft(3, '0')}.mp3';

String _taskId(Reciter reciter, int surah) => '${reciter.slug}/$surah';

abstract class DownloadStore extends ChangeNotifier {
  bool isDownloaded(Reciter reciter, int surah);

  /// Null when this surah is not downloading.
  double? progress(Reciter reciter, int surah);

  /// Path to the saved file, or null when it is not downloaded.
  String? localPath(Reciter reciter, int surah);

  int downloadedCount(Reciter reciter);

  /// Arabic message about the last download that failed, if any.
  String? get lastError;

  Future<void> download(Reciter reciter, int surah);
  Future<void> downloadAll(Reciter reciter);
  Future<void> cancel(Reciter reciter, int surah);
  Future<void> delete(Reciter reciter, int surah);
  Future<void> deleteAll(Reciter reciter);
}

class FileDownloadStore extends DownloadStore {
  FileDownloadStore({required this.root, required this.downloader});

  /// The app's documents folder.
  final Directory root;
  final AudioDownloader downloader;

  final _downloaded = <String, Set<int>>{};
  final _progress = <String, double>{};
  StreamSubscription<DownloadEvent>? _subscription;
  String? _lastError;

  @override
  String? get lastError => _lastError;

  /// Finds surahs saved earlier and starts listening for download updates.
  Future<void> init() async {
    for (final reciter in reciters) {
      final dir = Directory('${root.path}/audio/${reciter.slug}');
      if (!dir.existsSync()) continue;
      final saved = _downloaded.putIfAbsent(reciter.slug, () => <int>{});
      await for (final entity in dir.list()) {
        final match = RegExp(r'[/\\](\d{3})\.mp3$').firstMatch(entity.path);
        if (entity is File && match != null) saved.add(int.parse(match[1]!));
      }
    }
    _subscription = downloader.updates.listen(_onEvent);
    notifyListeners();
  }

  void _onEvent(DownloadEvent event) {
    final slash = event.taskId.lastIndexOf('/');
    if (slash < 0) return;
    final slug = event.taskId.substring(0, slash);
    final surah = int.tryParse(event.taskId.substring(slash + 1));
    if (surah == null) return;
    switch (event.state) {
      case DownloadState.running:
        _progress[event.taskId] = event.progress ?? _progress[event.taskId] ?? 0;
      case DownloadState.complete:
        _progress.remove(event.taskId);
        _downloaded.putIfAbsent(slug, () => <int>{}).add(surah);
      case DownloadState.failed:
        _progress.remove(event.taskId);
        _lastError = 'تعذّر تحميل السورة، تحقّق من الاتصال بالإنترنت وحاول مرة أخرى';
      case DownloadState.canceled:
        _progress.remove(event.taskId);
    }
    notifyListeners();
  }

  String _absolutePath(Reciter reciter, int surah) =>
      '${root.path}/${relativeAudioPath(reciter, surah)}';

  @override
  bool isDownloaded(Reciter reciter, int surah) =>
      _downloaded[reciter.slug]?.contains(surah) ?? false;

  @override
  double? progress(Reciter reciter, int surah) => _progress[_taskId(reciter, surah)];

  @override
  String? localPath(Reciter reciter, int surah) =>
      isDownloaded(reciter, surah) ? _absolutePath(reciter, surah) : null;

  @override
  int downloadedCount(Reciter reciter) => _downloaded[reciter.slug]?.length ?? 0;

  @override
  Future<void> download(Reciter reciter, int surah) async {
    final id = _taskId(reciter, surah);
    if (isDownloaded(reciter, surah) || _progress.containsKey(id)) return;
    _progress[id] = 0;
    _lastError = null;
    notifyListeners();
    await downloader.start(
      taskId: id,
      url: reciter.surahUrl(surah),
      filePath: _absolutePath(reciter, surah),
      title: '${surahs[surah - 1].name} — ${reciter.name}',
    );
  }

  @override
  Future<void> downloadAll(Reciter reciter) async {
    for (var surah = 1; surah <= 114; surah++) {
      await download(reciter, surah);
    }
  }

  @override
  Future<void> cancel(Reciter reciter, int surah) async {
    final id = _taskId(reciter, surah);
    _progress.remove(id);
    notifyListeners();
    await downloader.cancel(id);
  }

  @override
  Future<void> delete(Reciter reciter, int surah) async {
    final file = File(_absolutePath(reciter, surah));
    if (file.existsSync()) await file.delete();
    _downloaded[reciter.slug]?.remove(surah);
    notifyListeners();
  }

  @override
  Future<void> deleteAll(Reciter reciter) async {
    for (var surah = 1; surah <= 114; surah++) {
      if (_progress.containsKey(_taskId(reciter, surah))) await cancel(reciter, surah);
    }
    final dir = Directory('${root.path}/audio/${reciter.slug}');
    if (dir.existsSync()) await dir.delete(recursive: true);
    _downloaded.remove(reciter.slug);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
