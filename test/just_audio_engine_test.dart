import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:quran/services/just_audio_engine.dart';
import 'package:quran/services/quran_player.dart';

void main() {
  test('queue items become audio sources with lock-screen details', () {
    final source = toAudioSource(QueueItem(
      id: 'maher-muaiqly/18',
      uri: Uri.parse('https://cdn.mp3quran.net/audio/maher-muaiqly/r1/018.mp3'),
      title: 'الكهف',
      artist: 'ماهر المعيقلي',
    )) as UriAudioSource;
    expect(source.uri.toString(), 'https://cdn.mp3quran.net/audio/maher-muaiqly/r1/018.mp3');
    final item = source.tag as MediaItem;
    expect(item.id, 'maher-muaiqly/18');
    expect(item.title, 'الكهف');
    expect(item.artist, 'ماهر المعيقلي');
    expect(item.album, 'القرآن الكريم');
  });
}
