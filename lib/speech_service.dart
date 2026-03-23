import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/foundation.dart';

class SpeechService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;

  // Expose speech to text for accessing recognized words
  stt.SpeechToText get speechToText => _speechToText;

  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;

  /// Initialize speech recognition
  Future<bool> initialize() async {
    try {
      bool available = await _speechToText.initialize(
        onError: (error) {
          if (kDebugMode) {
            print('Error: $error');
          }
        },
        onStatus: (status) {
          if (kDebugMode) {
            print('Status: $status');
          }
        },
      );
      _isInitialized = available;
      if (kDebugMode) {
        print('Speech recognition initialized: $available');
      }
      return available;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing speech recognition: $e');
      }
      return false;
    }
  }

  /// Start listening for speech
  Future<String> startListening({
    String languageCode = 'en_US',
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        return 'Speech recognition not available';
      }
    }

    String recognizedText = '';

    try {
      _isListening = true;
      await _speechToText.listen(
        onResult: (result) {
          recognizedText = result.recognizedWords;
          if (kDebugMode) {
            print('Recognized: $recognizedText');
          }
        },
        localeId: languageCode,
      );
      return recognizedText;
    } catch (e) {
      if (kDebugMode) {
        print('Error starting listening: $e');
      }
      return 'Error: $e';
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    _isListening = false;
    await _speechToText.stop();
  }

  /// Cancel listening
  Future<void> cancelListening() async {
    _isListening = false;
    await _speechToText.cancel();
  }

  /// Get available languages
  Future<List<String>> getAvailableLanguages() async {
    try {
      final locales = await _speechToText.locales();
      return locales.map((locale) => locale.localeId).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting available languages: $e');
      }
      return ['en_US'];
    }
  }

  /// Dispose resources
  void dispose() {
    _speechToText.cancel();
  }

  /// Detect threat keywords in recognized text
  bool detectThreatKeywords(String text) {
    final threatKeywords = [
      'help',
      'emergency',
      'police',
      'danger',
      'attack',
      'rape',
      'assault',
      'robbery',
      'kidnap',
      'abuse',
      'threat',
      'violent',
      'harass',
      'molest',
      'scary',
      'afraid',
      'terrified',
      'panic',
    ];

    final lowerText = text.toLowerCase();
    for (final keyword in threatKeywords) {
      if (lowerText.contains(keyword)) {
        return true;
      }
    }
    return false;
  }

  /// Detect emotional keywords in recognized text
  bool detectEmotionalKeywords(String text) {
    final emotionalKeywords = [
      'scared',
      'worried',
      'anxious',
      'nervous',
      'uncomfortable',
      'uneasy',
      'suspicious',
      'strange',
      'odd',
      'wrong',
      'off',
      'bad',
      'terrible',
      'awful',
      'horrible',
    ];

    final lowerText = text.toLowerCase();
    for (final keyword in emotionalKeywords) {
      if (lowerText.contains(keyword)) {
        return true;
      }
    }
    return false;
  }
}
