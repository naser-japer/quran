import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/download_store.dart';
import 'services/quran_player.dart';
import 'theme/app_theme.dart';

/// Gives every screen access to the player and the downloads.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.player, required this.downloads, required super.child});

  final QuranPlayer player;
  final DownloadStore downloads;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope old) => old.player != player || old.downloads != downloads;
}

/// The root of the app: Arabic, right-to-left.
class QuranApp extends StatefulWidget {
  const QuranApp({super.key, required this.player, required this.downloads});

  final QuranPlayer player;
  final DownloadStore downloads;

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  String? _shownPlayerError;
  String? _shownDownloadError;

  @override
  void initState() {
    super.initState();
    widget.player.addListener(_onPlayerChanged);
    widget.downloads.addListener(_onDownloadsChanged);
  }

  @override
  void dispose() {
    widget.player.removeListener(_onPlayerChanged);
    widget.downloads.removeListener(_onDownloadsChanged);
    super.dispose();
  }

  void _onPlayerChanged() {
    final message = widget.player.errorMessage;
    if (message != null && message != _shownPlayerError) _show(message);
    _shownPlayerError = message;
  }

  void _onDownloadsChanged() {
    final message = widget.downloads.lastError;
    if (message != null && message != _shownDownloadError) _show(message);
    _shownDownloadError = message;
  }

  void _show(String message) {
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      player: widget.player,
      downloads: widget.downloads,
      child: MaterialApp(
        title: 'القرآن الكريم',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        scaffoldMessengerKey: _messenger,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeScreen(),
      ),
    );
  }
}
