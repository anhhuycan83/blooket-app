import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'storage_service.dart';

/// Text-to-Speech service with automatic language detection and a
/// user-configurable speaking rate.
///
/// The curriculum mixes four languages on the same screen:
///  * Korean     (Hangul)             -> ko-KR
///  * Chinese    (Han characters)     -> zh-CN
///  * Vietnamese (explanation text)   -> vi-VN
///  * English    (Cambridge / TOEIC)  -> en-US
///
/// Hard-coding a single language (the old behaviour: always `en-US`) made
/// Korean cards read with English phonetics and Vietnamese text lose its tones,
/// which is why speech sounded unnatural on iPad/Safari, PC and Android.
class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  String _currentLang = '';
  bool _voiceSelected = false;

  /// App-facing playback multiplier: **1.0 = normal**, 0.5 = half speed,
  /// and 2.0 = double speed. Native Android's flutter_tts API uses a
  /// different scale (0.5 = normal), so convert only at the plugin boundary.
  static const double minRate = 0.5;
  static const double maxRate = 2.0;
  static const double defaultRate = 1.0;

  static bool get _isNativeAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @visibleForTesting
  static double toPluginRate(double appRate, {required bool isNativeAndroid}) =>
      isNativeAndroid ? appRate / 2.0 : appRate;

  /// Old app values were sent directly to flutter_tts. On Android, the plugin
  /// doubled them before calling TextToSpeech, so migrate saved preferences
  /// into the app-facing multiplier scale once (bounded by the current slider).
  @visibleForTesting
  static double migrateLegacyAndroidRate(double legacyRate) =>
      _clampRate(legacyRate * 2.0);

  double _speechRate = defaultRate;
  double get speechRate => _speechRate;

  static const String _fallbackLang = 'en-US';

  static final RegExp _hangul = RegExp(r'[\uAC00-\uD7A3\u1100-\u11FF\u3130-\u318F]');
  static final RegExp _chinese = RegExp(r'[\u4E00-\u9FFF\u3400-\u4DBF]');
  static final RegExp _vietnamese = RegExp(
    '[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ'
    'ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬĐÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴ]',
  );

  /// Detects which BCP-47 language tag should read [text].
  ///
  /// Order matters: Hangul first (Korean text may contain Hanja), then Han
  /// characters, then Vietnamese diacritics, otherwise English.
  static String detectLanguage(String text) {
    if (_hangul.hasMatch(text)) return 'ko-KR';
    if (_chinese.hasMatch(text)) return 'zh-CN';
    if (_vietnamese.hasMatch(text)) return 'vi-VN';
    return _fallbackLang;
  }

  /// Short samples used by the "Nghe thử" buttons in Settings.
  static const Map<String, String> sampleTexts = {
    'vi-VN': 'Xin chào các bạn',
    'en-US': 'Hello everyone',
    'ko-KR': '안녕하세요',
    'zh-CN': '你好，大家好',
  };

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _flutterTts.setPitch(1.0);
      final storage = StorageService();
      final savedRate = await storage.getSpeechRate();
      final hasSavedRate = await storage.hasSavedSpeechRate();
      final storedScaleVersion = await storage.getSpeechRateScaleVersion();
      if (_isNativeAndroid &&
          hasSavedRate &&
          storedScaleVersion < StorageService.speechRateScaleVersion) {
        _speechRate = migrateLegacyAndroidRate(savedRate);
        await storage.setSpeechRate(_speechRate);
      } else {
        _speechRate = _clampRate(savedRate);
      }
      await _flutterTts.setSpeechRate(
        toPluginRate(_speechRate, isNativeAndroid: _isNativeAndroid),
      );
      await _applyLanguage(_fallbackLang);
      _isInitialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  static double _clampRate(double rate) {
    if (rate.isNaN) return defaultRate;
    if (rate < minRate) return minRate;
    if (rate > maxRate) return maxRate;
    return rate;
  }

  /// Applies and persists a new speaking rate (1.0 = normal).
  Future<void> setSpeechRate(double rate) async {
    final next = _clampRate(rate);
    _speechRate = next;
    try {
      await _flutterTts.stop();
      await _flutterTts.setSpeechRate(
        toPluginRate(next, isNativeAndroid: _isNativeAndroid),
      );
      await StorageService().setSpeechRate(next);
    } catch (e) {
      debugPrint('TTS setSpeechRate error: $e');
    }
  }

  Future<void> resetSpeechRate() => setSpeechRate(defaultRate);

  /// Human readable label for a given rate.
  static String describeRate(double rate) {
    if (rate < 0.85) return 'Chậm';
    if (rate <= 1.15) return 'Bình thường';
    return 'Nhanh';
  }

  /// Removes markup that should not be spoken.
  ///
  /// * `[...]` tags (phonetic hints such as `[TOEIC 750+]`) are always dropped.
  /// * For Korean, the romanisation inside `(...)` is dropped too, otherwise the
  ///   Korean voice reads Latin letters with Korean phonetics and sounds wrong.
  static String cleanForSpeech(String text, String lang) {
    var out = text.replaceAll(RegExp(r'\[.*?\]'), ' ');
    if (lang == 'ko-KR') {
      out = out.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    }
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _applyLanguage(String lang) async {
    if (_currentLang != lang) {
      try {
        await _flutterTts.setLanguage(lang);
        _currentLang = lang;
        // Voices may load late on Web, so keep retrying until one matches.
        _voiceSelected = false;
      } catch (e) {
        debugPrint('TTS setLanguage($lang) error: $e');
        return;
      }
    }
    if (!_voiceSelected) {
      _voiceSelected = await _selectVoiceFor(lang);
    }
  }

  Future<bool> _selectVoiceFor(String lang) async {
    try {
      final voices = await _flutterTts.getVoices;
      if (voices is! List) return false;
      final prefix = lang.split('-').first.toLowerCase();
      for (final entry in voices) {
        if (entry is! Map) continue;
        final locale = (entry['locale'] ?? entry['language'] ?? '').toString().toLowerCase();
        if (locale.startsWith(prefix)) {
          final voice = <String, String>{};
          entry.forEach((k, v) => voice[k.toString()] = v.toString());
          await _flutterTts.setVoice(voice);
          return true;
        }
      }
      debugPrint('TTS: no installed voice matched "$lang", using platform default');
    } catch (e) {
      debugPrint('TTS getVoices error: $e');
    }
    return false;
  }

  /// Speaks [text] using the language detected from its content,
  /// unless [forceLang] is provided.
  Future<void> speak(String text, {String? forceLang}) async {
    try {
      if (!_isInitialized) {
        await init();
      }
      final lang = forceLang ?? detectLanguage(text);
      final cleanText = cleanForSpeech(text, lang);
      if (cleanText.isEmpty) return;

      await _flutterTts.stop();
      await _applyLanguage(lang);
      await _flutterTts.speak(cleanText);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  /// Speaks the built-in sample for [lang] (used by the Settings preview).
  Future<void> speakSample(String lang) async {
    final sample = sampleTexts[lang];
    if (sample == null) return;
    await speak(sample, forceLang: lang);
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
  }
}
