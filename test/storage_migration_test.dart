import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migration removes only legacy progress and preserves TTS', () async {
    SharedPreferences.setMockInitialValues({
      'blooket_progress_lesson_1': '{"score": 42}',
      'blooket_progress_lesson_2': 'invalid legacy data',
      'blooket_total_flags': 12,
      'blooket_daily_streak': 3,
      'blooket_speech_rate': 1.25,
      'blooket_speech_rate_scale_version': 1,
      'blooket_progress': 'unrelated',
      'other_setting': true,
    });
    final prefs = await SharedPreferences.getInstance();
    await StorageService().migrateLegacyProgress();

    expect(prefs.containsKey('blooket_progress_lesson_1'), isFalse);
    expect(prefs.containsKey('blooket_progress_lesson_2'), isFalse);
    expect(prefs.containsKey('blooket_total_flags'), isFalse);
    expect(prefs.containsKey('blooket_daily_streak'), isFalse);
    expect(prefs.getDouble('blooket_speech_rate'), 1.25);
    expect(prefs.getInt('blooket_speech_rate_scale_version'), 1);
    expect(prefs.getString('blooket_progress'), 'unrelated');
    expect(prefs.getBool('other_setting'), isTrue);
  });

  test('migration runs once and preserves subsequently created progress', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await StorageService().migrateLegacyProgress();
    await prefs.setString('blooket_progress_new', 'new progress');
    await prefs.setInt('blooket_total_flags', 5);
    await StorageService().migrateLegacyProgress();

    expect(prefs.getString('blooket_progress_new'), 'new progress');
    expect(prefs.getInt('blooket_total_flags'), 5);
  });
}
