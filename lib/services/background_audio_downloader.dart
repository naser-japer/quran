/// Real downloads with `background_downloader`: they keep going when the app
/// is in the background and show a progress notification.
library;

import 'package:background_downloader/background_downloader.dart';

import 'download_store.dart';

const _group = 'quran';

/// Translates the library's updates into the app's [DownloadEvent]s.
DownloadEvent? toDownloadEvent(TaskUpdate update) {
  final id = update.task.taskId;
  switch (update) {
    case TaskStatusUpdate(:final status):
      return DownloadEvent(id, switch (status) {
        TaskStatus.complete => DownloadState.complete,
        TaskStatus.canceled => DownloadState.canceled,
        TaskStatus.failed || TaskStatus.notFound => DownloadState.failed,
        _ => DownloadState.running,
      });
    case TaskProgressUpdate(:final progress):
      if (progress < 0) return null;
      return DownloadEvent(id, DownloadState.running, progress: progress);
  }
}

class BackgroundAudioDownloader implements AudioDownloader {
  BackgroundAudioDownloader._();

  /// Sets up notifications and long-download support, and picks up downloads
  /// that finished while the app was closed.
  static Future<BackgroundAudioDownloader> create() async {
    final downloader = FileDownloader();
    await downloader.configure(
      androidConfig: [(Config.runInForeground, Config.always)],
    );
    // One combined notification for all downloads, so "download all" doesn't
    // fill the notification shade with 114 entries.
    downloader.configureNotificationForGroup(
      _group,
      running: const TaskNotification('تحميل القرآن الكريم', 'تم تحميل {numFinished} من {numTotal}'),
      complete: const TaskNotification('تحميل القرآن الكريم', 'اكتمل تحميل {numFinished} سورة'),
      error: const TaskNotification('تحميل القرآن الكريم', 'تعذّر تحميل {numFailed} سورة'),
      progressBar: true,
      groupNotificationId: 'quran-downloads',
    );
    await downloader.trackTasksInGroup(_group);
    await downloader.start();
    if (await downloader.permissions.status(PermissionType.notifications) !=
        PermissionStatus.granted) {
      await downloader.permissions.request(PermissionType.notifications);
    }
    return BackgroundAudioDownloader._();
  }

  @override
  Stream<DownloadEvent> get updates => FileDownloader()
      .updates
      .map(toDownloadEvent)
      .where((e) => e != null)
      .cast<DownloadEvent>();

  @override
  Future<void> start({
    required String taskId,
    required Uri url,
    required String filePath,
    required String title,
  }) async {
    final (baseDirectory, directory, filename) = await Task.split(filePath: filePath);
    await FileDownloader().enqueue(DownloadTask(
      taskId: taskId,
      url: url.toString(),
      baseDirectory: baseDirectory,
      directory: directory,
      filename: filename,
      group: _group,
      displayName: title,
      updates: Updates.statusAndProgress,
      retries: 3,
      allowPause: true,
    ));
  }

  @override
  Future<void> cancel(String taskId) => FileDownloader().cancelTaskWithId(taskId);
}
