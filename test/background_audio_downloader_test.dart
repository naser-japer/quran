import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/services/background_audio_downloader.dart';
import 'package:quran/services/download_store.dart';

void main() {
  final task = DownloadTask(taskId: 'maher-muaiqly/18', url: 'https://example.com/018.mp3');

  test('status updates map to download states', () {
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.complete))!.state, DownloadState.complete);
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.failed))!.state, DownloadState.failed);
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.notFound))!.state, DownloadState.failed);
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.canceled))!.state, DownloadState.canceled);
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.running))!.state, DownloadState.running);
    expect(toDownloadEvent(TaskStatusUpdate(task, TaskStatus.complete))!.taskId, 'maher-muaiqly/18');
  });

  test('progress updates carry the fraction; special negative values are dropped', () {
    final event = toDownloadEvent(TaskProgressUpdate(task, 0.25))!;
    expect(event.state, DownloadState.running);
    expect(event.progress, 0.25);
    expect(toDownloadEvent(TaskProgressUpdate(task, -1)), isNull);
  });
}
