import 'package:audio_service/audio_service.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:scaled_app/scaled_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strontianite/handlers/alarms_handler.dart';
import 'package:strontianite/handlers/audio_handler.dart';
import 'package:strontianite/handlers/wallpapers_handler.dart';
import 'package:strontianite/providers/settings_provider.dart';
import 'package:strontianite/utils/ytm_utils.dart';
import 'package:strontianite/views/desktop.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

late ProviderContainer container;

late MyAudioHandler audioHandler;

final themeColor = ValueNotifier<Color>(Colors.blue);

void main() async {
  ScaledWidgetsFlutterBinding.ensureInitialized(
    scaleFactor: (size) {
      final scale = container.read(settingsProvider).uiScale;
      return size.width / scale;
    },
  );

  final prefs = await SharedPreferences.getInstance();

  JustAudioMediaKit.ensureInitialized();

  container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );

  audioHandler = await AudioService.init(
    builder: () => MyAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'dev.ingstudios.strontianite.channel.audio',
      androidNotificationChannelName: 'Strontianite Audio Playback',
      androidNotificationOngoing: true,
    ),
  );

  AlarmsHandler.init();
  WallpapersHandler.init();

  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    themeColor.value =
        container.read(settingsProvider).themeColor.toColor() ??
        Color(0xFF00A1BC);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeColor,
      builder: (context, value, child) {
        return M3EMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Strontianite',
          data: M3EThemeData(colorScheme: .fromSeed(value)),
          fontFamily: 'Google Sans Flex',
          autoTheming: true,
          dynamicColoring: false,
          drawUnderSystemBars: true,
          home: SafeArea(child: Scaffold(body: Desktop())),
        );
      },
    );
  }

  @override
  void dispose() {
    audioHandler.stop();
    YtmUtils.dispose();
    themeColor.dispose();
    super.dispose();
  }
}
