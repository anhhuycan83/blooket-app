import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-Speech service with automatic language detection.
///
/// The curriculum mixes three languages on the same screen:
///  * Korean  (Hangul)                -> ko-KR
///  * Vietnamese (explanation text)   -> vi-VN
///  * English  (Cambridge / TOEIC)    -> en-US
///
/// Hard-coding a single language (the old behaviour: always `en-US`) makes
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

  static const String _fallbackLang = 'en-US';

  static final RegExp _hangul = RegExp(r'[\uAC00-\uD7A3\u1100-\u11FF\u3130-\u318F]');
  static final RegExp _vietnamese = RegExp(
    '[àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵ'
    'ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬĐÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴ]',
  );

  /// Detects which BCP-47 language tag should read [text].
  static String detectLanguage(String text) {
    if (_hangul.hasMatch(text)) return 'ko-KR';
    if (_vietnamese.hasMatch(text)) return 'vi-VN';
    return _fallbackLang;
  }

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _flutterTts.setPitch(1.0);
      // Slightly slower for young learners.
      await _flutterTts.setSpeechRate(0.45);
      await _applyLanguage(_fallbackLang);
      _isInitialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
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

  /// Speaks [text] using the language detected from its content.
  Future<void> speak(String text) async {
    try {
      if (!_isInitialized) {
        await init();
      }
      final lang = detectLanguage(text);
      final cleanText = cleanForSpeech(text, lang);
      if (cleanText.isEmpty) return;

      await _flutterTts.stop();
      await _applyLanguage(lang);
      await _flutterTts.speak(cleanText);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
  }
}
