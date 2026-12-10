import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/tts_service.dart';
import 'ui/screens/subjects_screen.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService().migrateLegacyProgress();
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
