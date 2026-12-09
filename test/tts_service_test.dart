import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:frontend/services/tts_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('TTS playback-rate mapping', () {
    test('Android maps app multipliers to flutter_tts Android scale', () {
      expect(
        TtsService.toPluginRate(0.5, isNativeAndroid: true),
        closeTo(0.25, 0.0001),
      );
      expect(
        TtsService.toPluginRate(1.0, isNativeAndroid: true),
        closeTo(0.5, 0.0001),
      );
      expect(
        TtsService.toPluginRate(2.0, isNativeAndroid: true),
        closeTo(1.0, 0.0001),
      );
    });

    test('Web keeps the Web Speech API multiplier unchanged', () {
      expect(TtsService.toPluginRate(0.5, isNativeAndroid: false), 0.5);
      expect(TtsService.toPluginRate(1.0, isNativeAndroid: false), 1.0);
      expect(TtsService.toPluginRate(2.0, isNativeAndroid: false), 2.0);
    });

    test('legacy Android preferences migrate to their effective app speed', () {
      expect(TtsService.migrateLegacyAndroidRate(0.5), 1.0);
      expect(TtsService.migrateLegacyAndroidRate(0.75), 1.5);
      expect(TtsService.migrateLegacyAndroidRate(1.0), 2.0);
      expect(TtsService.migrateLegacyAndroidRate(2.0), 2.0);
      expect(TtsService.migrateLegacyAndroidRate(double.nan), 1.0);
    });
  });

  group('TTS rate preference metadata', () {
    test('newly saved rate is marked as using the current scale', () async {
      final storage = StorageService();

      expect(await storage.getSpeechRate(), 1.0);
      expect(await storage.hasSavedSpeechRate(), isFalse);
      expect(await storage.getSpeechRateScaleVersion(), 0);

      await storage.setSpeechRate(1.25);

      expect(await storage.getSpeechRate(), 1.25);
      expect(await storage.hasSavedSpeechRate(), isTrue);
      expect(
        await storage.getSpeechRateScaleVersion(),
        StorageService.speechRateScaleVersion,
      );
    });
  });
}
