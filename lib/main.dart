import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kDebugMode, kIsWeb, TargetPlatform;
import 'package:dpad/dpad.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:media_kit/media_kit.dart';
import 'package:iptv_player_sports/features/splash/splash_screen.dart';
import 'package:iptv_player_sports/features/epg/data/epg_xml_repository.dart';
import 'package:iptv_player_sports/core/utils/tv_detector.dart';
import 'package:iptv_player_sports/core/media/media_session_handler.dart';
import 'package:google_fonts/google_fonts.dart';

late final AudioHandler audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  MediaKit.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await EpgXmlRepository.initializeBackgroundRefresh();
  }
  await TvDetector.detect();
  if (kDebugMode) {
    debugPrint('[TvDetector] isTv=${TvDetector.isTv}');
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      audioHandler = await AudioService.init(
        builder: () => MediaSessionHandler(),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.smptv.iptv.audio',
          androidNotificationChannelName: 'SMP SPORTS',
          androidNotificationOngoing: false,
          androidStopForegroundOnPause: false,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('AudioService initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      audioHandler = MediaSessionHandler();
    }
  } else {
    audioHandler = MediaSessionHandler();
  }
  runApp(const IPTVPlayerApp());
}

class IPTVPlayerApp extends StatelessWidget {
  const IPTVPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SMP SPORTS',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9C6ADE),
          brightness: Brightness.light,
        ).copyWith(
          primary: const Color(0xFF7B3FD4),
          secondary: const Color(0xFF9C6ADE),
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF2D1B4E),
          onSurfaceVariant: const Color(0xFF5A4A7A),
          outline: const Color(0xFFD8C7F0),
          primaryContainer: const Color(0xFFEDE4FA),
          onPrimaryContainer: const Color(0xFF2D1B4E),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3EAFB),
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData(brightness: Brightness.light).textTheme,
        ).apply(
          bodyColor: const Color(0xFF2D1B4E),
          displayColor: const Color(0xFF2D1B4E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFFFF),
          elevation: 0,
          centerTitle: true,
          foregroundColor: Color(0xFF2D1B4E),
          iconTheme: IconThemeData(color: Color(0xFF7B3FD4)),
          titleTextStyle: TextStyle(
            color: Color(0xFF2D1B4E),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFFFFFFFF),
          selectedItemColor: Color(0xFF7B3FD4),
          unselectedItemColor: Color(0xFF8A7AAE),
          type: BottomNavigationBarType.fixed,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFEDE4FA),
          hintStyle: TextStyle(color: Color(0xFF8A7AAE)),
          labelStyle: TextStyle(color: Color(0xFF5A4A7A)),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFD8C7F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF7B3FD4)),
          ),
        ),
        dividerColor: const Color(0xFFD8C7F0),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFFFF),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFD8C7F0), width: 1),
          ),
        ),
      ),
      home: const SplashScreen(),
    );

    return TvDetector.isTv ? Dpad(child: app) : app;
  }
}
