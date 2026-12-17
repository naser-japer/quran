import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'services/background_audio_downloader.dart';
import 'services/download_store.dart';
import 'services/just_audio_engine.dart';
import 'services/quran_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final engine = await JustAudioEngine.create();
  final downloads = FileDownloadStore(
    root: await getApplicationDocumentsDirectory(),
    downloader: await BackgroundAudioDownloader.create(),
  );
  await downloads.init();
  final player = EngineQuranPlayer(engine: engine, downloads: downloads);
  runApp(QuranApp(player: player, downloads: downloads));
}
