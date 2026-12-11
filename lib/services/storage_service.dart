import 'package:shared_preferences/shared_preferences.dart';

/// Reports whether the persisted setting could be read after a failed save.
class ShufflePreferenceSaveException implements Exception {
  final bool? restoredValue;
  const ShufflePreferenceSaveException(this.restoredValue);
}

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _progressKeyPrefix = 'blooket_progress_';
  static const String _totalFlagsKey = 'blooket_total_flags';
  static const String _streakKey = 'blooket_daily_streak';
  static const String _progressMigrationKey = 'blooket_legacy_cleanup_v1';

  /// Remove legacy progress once, without affecting TTS or other preferences.
  Future<void> migrateLegacyProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_progressMigrationKey) == true) return;

    final keys = prefs.getKeys().where((key) =>
        key.startsWith(_progressKeyPrefix) ||
        key == _totalFlagsKey ||
        key == _streakKey).toList();
    for (final key in keys) {
      if (!await prefs.remove(key)) {
        throw StateError('Failed to remove legacy preference: $key');
      }
    }
    if (!await prefs.setBool(_progressMigrationKey, true)) {
      throw StateError('Failed to save progress migration marker');
    }
  }
  static const String _shuffleAnswersKey = 'blooket_shuffle_answers';
  bool _shuffleCacheUnreliable = false;

  Future<bool> getShuffleAnswers() async {
    final prefs = await SharedPreferences.getInstance();
    if (_shuffleCacheUnreliable) {
      await prefs.reload();
      _shuffleCacheUnreliable = false;
    }
    return prefs.getBool(_shuffleAnswersKey) ?? true;
  }

  Future<void> setShuffleAnswers(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      if (!await prefs.setBool(_shuffleAnswersKey, value)) {
        throw StateError('Failed to save shuffle preference');
      }
      _shuffleCacheUnreliable = false;
    } catch (_) {
      // The plugin updates its cache before the platform reports success.
      // Reload the actual persisted value rather than trusting that cache.
      _shuffleCacheUnreliable = true;
      bool? restored;
      try {
        await prefs.reload();
        restored = prefs.getBool(_shuffleAnswersKey) ?? true;
        _shuffleCacheUnreliable = false;
      } catch (_) {
        // A later read must retry the reload; the cache cannot be trusted.
      }
      throw ShufflePreferenceSaveException(restored);
    }
  }

  static const String _speechRateKey = 'blooket_speech_rate';
  static const String _speechRateScaleVersionKey =
      'blooket_speech_rate_scale_version';
  static const int speechRateScaleVersion = 1;

  /// App-facing TTS multiplier. 1.0 is the normal speed.
  Future<double> getSpeechRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_speechRateKey) ?? 1.0;
  }

  Future<bool> hasSavedSpeechRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_speechRateKey);
  }

  Future<int> getSpeechRateScaleVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_speechRateScaleVersionKey) ?? 0;
  }

  Future<void> setSpeechRate(double rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_speechRateKey, rate);
    await prefs.setInt(
      _speechRateScaleVersionKey,
      speechRateScaleVersion,
    );
  }

}
