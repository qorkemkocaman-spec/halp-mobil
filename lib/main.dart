import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'services/audio_service.dart';
import 'services/data_loader.dart';
import 'services/storage_service.dart';
import 'theme/halp_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tam ekran oyun deneyimi
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Future.wait([
    HalpStorageService.instance.init(),
    HalpDataLoader.instance.loadAll(),
  ]);
  await HalpAudioService.instance.init(
    initialEnabled: HalpStorageService.instance.soundEnabled,
  );

  runApp(const HalpMobilApp());
}

class HalpMobilApp extends StatefulWidget {
  const HalpMobilApp({super.key});

  @override
  State<HalpMobilApp> createState() => _HalpMobilAppState();
}

class _HalpMobilAppState extends State<HalpMobilApp> {
  Timer? _minuteTimer;

  @override
  void initState() {
    super.initState();
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      HalpStorageService.instance.incrementActiveMinute();
    });
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Halp',
      debugShowCheckedModeBanner: false,
      theme: HalpTheme.buildTheme(),
      home: const HomeScreen(),
    );
  }
}
