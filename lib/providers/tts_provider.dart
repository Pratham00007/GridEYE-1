import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TTSProvider extends ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isPlaying = false;
  String _currentlySpeaking = '';
  double _speechRate = 0.5;
  double _pitch = 1.0;
  String _language = 'en-US';

  // Getters
  bool get isPlaying => _isPlaying;
  String get currentlySpeaking => _currentlySpeaking;
  double get speechRate => _speechRate;
  double get pitch => _pitch;
  String get language => _language;

  TTSProvider() {
    _initializeTTS();
    _loadSettings();
  }

  // Initialize TTS
  void _initializeTTS() async {
    await _flutterTts.setSharedInstance(true);
    
    _flutterTts.setStartHandler(() {
      _isPlaying = true;
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      _isPlaying = false;
      _currentlySpeaking = '';
      notifyListeners();
    });

    _flutterTts.setCancelHandler(() {
      _isPlaying = false;
      _currentlySpeaking = '';
      notifyListeners();
    });

    _flutterTts.setErrorHandler((msg) {
      debugPrint('TTS Error: $msg');
      _isPlaying = false;
      _currentlySpeaking = '';
      notifyListeners();
    });

    // Set initial settings
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setPitch(_pitch);
    await _flutterTts.setLanguage(_language);
  }

  // Load saved settings
  void _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _speechRate = prefs.getDouble('tts_speech_rate') ?? 0.5;
      _pitch = prefs.getDouble('tts_pitch') ?? 1.0;
      _language = prefs.getString('tts_language') ?? 'en-US';
      
      await _flutterTts.setSpeechRate(_speechRate);
      await _flutterTts.setPitch(_pitch);
      await _flutterTts.setLanguage(_language);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load TTS settings: $e');
    }
  }

  // Speak text
  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    try {
      await stop(); // Stop any current speech
      
      _currentlySpeaking = text;
      notifyListeners();
      
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint('TTS Speak Error: $e');
      _isPlaying = false;
      _currentlySpeaking = '';
      notifyListeners();
    }
  }

  // Stop speaking
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isPlaying = false;
      _currentlySpeaking = '';
      notifyListeners();
    } catch (e) {
      debugPrint('TTS Stop Error: $e');
    }
  }

  // Pause/Resume speaking
  Future<void> togglePlayback() async {
    try {
      if (_isPlaying) {
        await _flutterTts.pause();
        _isPlaying = false;
      } else if (_currentlySpeaking.isNotEmpty) {
        await _flutterTts.speak(_currentlySpeaking);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('TTS Toggle Error: $e');
    }
  }

  // Set speech rate
  Future<void> setSpeechRate(double rate) async {
    try {
      _speechRate = rate;
      await _flutterTts.setSpeechRate(rate);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to set speech rate: $e');
    }
  }

  // Set pitch
  Future<void> setPitch(double pitchValue) async {
    try {
      _pitch = pitchValue;
      await _flutterTts.setPitch(pitchValue);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to set pitch: $e');
    }
  }

  // Set language
  Future<void> setLanguage(String languageCode) async {
    try {
      String ttsLanguage;
      switch (languageCode) {
        case 'hi':
          ttsLanguage = 'hi-IN';
          break;
        case 'en':
        default:
          ttsLanguage = 'en-US';
          break;
      }
      
      _language = ttsLanguage;
      await _flutterTts.setLanguage(ttsLanguage);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to set language: $e');
    }
  }

  // Save settings to preferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('tts_speech_rate', _speechRate);
      await prefs.setDouble('tts_pitch', _pitch);
      await prefs.setString('tts_language', _language);
    } catch (e) {
      debugPrint('Failed to save TTS settings: $e');
    }
  }

  // Get available voices
  Future<List<dynamic>> getAvailableVoices() async {
    try {
      final voices = await _flutterTts.getVoices;
      return voices.where((voice) => voice['locale'].toString().startsWith(_language.substring(0, 2))).toList();
    } catch (e) {
      debugPrint('Failed to get voices: $e');
      return [];
    }
  }

  // Set voice
  Future<void> setVoice(Map<String, String> voice) async {
    try {
      await _flutterTts.setVoice(voice);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to set voice: $e');
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}