import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();

  factory TtsService() {
    return _instance;
  }

  TtsService._internal();

  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      await _tts.setLanguage('en-IN');

      await _tts.setVolume(1.0);

      await _tts.setSpeechRate(0.40);

      await _tts.setPitch(1.05);

      _tts.setStartHandler(() {
        debugPrint('TTS started');
      });

      _tts.setCompletionHandler(() {
        debugPrint('TTS completed');
      });

      _tts.setErrorHandler((message) {
        debugPrint('TTS error: $message');
      });

      _initialized = true;

      debugPrint('TTS initialized successfully');
    } catch (e) {
      debugPrint('TTS initialization error: $e');
    }
  }

  Future<void> speak(String text) async {
    try {
      if (!_initialized) {
        await initialize();
      }

      await _tts.stop();

      debugPrint('TTS speaking: $text');

      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop error: $e');
    }
  }

  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch);
  }

  Future<void> setVolume(double volume) async {
    await _tts.setVolume(volume);
  }

  Future<List<dynamic>> getVoices() async {
    return await _tts.getVoices;
  }

  Future<List<dynamic>> getLanguages() async {
    return await _tts.getLanguages;
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}