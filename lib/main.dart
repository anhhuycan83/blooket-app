import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/tts_service.dart';
import 'ui/screens/subjects_screen.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await StorageService().migrateLegacyProgress();
  } catch (error) {
    // Keep the app usable if device storage is unavailable; retry on next launch.
    debugPrint('Could not remove legacy learning data: $error');
  }
  // Initialize Text to Speech service (Android CI/CD v1.0.0)
  await TtsService().init();
  runApp(const BlooketLearnApp());
}

class BlooketLearnApp extends StatelessWidget {
  const BlooketLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blooket Ôn Luyện',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SubjectsScreen(),
    );
  }
}
