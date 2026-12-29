import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/storage_service.dart';
import 'providers/app_state.dart';
import 'screens/home_shell.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final storage = await StorageService.init();

  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissions();
  await NotificationService.instance.rescheduleAllAlarms(
    shifts: storage.loadShifts(),
    settings: storage.loadSettings(),
  );

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
      ],
      child: const BcsFocusApp(),
    ),
  );
}

class BcsFocusApp extends ConsumerWidget {
  const BcsFocusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preset = ref.watch(
      appProvider.select((s) => s.settings.themePreset),
    );
    final palette = FlipPalette.of(preset);

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: palette.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: palette.background,
        systemNavigationBarIconBrightness: palette.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return MaterialApp(
      title: 'BCS Focus Planner',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(preset),
      home: const HomeShell(),
    );
  }
}
