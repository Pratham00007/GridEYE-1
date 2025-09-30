import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:vibration/vibration.dart';

class AppProvider extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  
  bool _isListening = false;
  bool _isProcessing = false;
  String _currentStatus = '';
  String _recognizedText = '';

  // Getters
  bool get isListening => _isListening;
  bool get isProcessing => _isProcessing;
  String get currentStatus => _currentStatus;
  String get recognizedText => _recognizedText;

  // Initialize speech recognition
  Future<void> initializeSpeech() async {
    try {
      await _speech.initialize(
        onError: (error) {
          debugPrint('Speech recognition error: $error');
          _setListening(false);
        },
        onStatus: (status) {
          debugPrint('Speech recognition status: $status');
          if (status == 'done' || status == 'notListening') {
            _setListening(false);
          }
        },
      );
    } catch (e) {
      debugPrint('Failed to initialize speech recognition: $e');
    }
  }

  // Start listening for speech input
  Future<String> startListening() async {
    if (!_speech.isAvailable) {
      await initializeSpeech();
    }

    if (!_speech.isAvailable) {
      throw Exception('Speech recognition not available');
    }

    _recognizedText = '';
    _setListening(true);
    _setStatus('Listening...');

    try {
      // Start vibration feedback
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100);
      }

      await _speech.listen(
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          notifyListeners();
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US', // Will be updated based on language settings
      );

      // Wait for speech to complete
      while (_isListening) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      _setStatus('');
      return _recognizedText;
    } catch (e) {
      _setListening(false);
      _setStatus('');
      throw Exception('Speech recognition failed: $e');
    }
  }

  // Stop listening
  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
    _setListening(false);
    _setStatus('');
  }

  // Set processing state
  void setProcessing(bool processing, [String status = '']) {
    _isProcessing = processing;
    _currentStatus = status;
    notifyListeners();

    // Provide haptic feedback during processing
    if (processing) {
      _startProcessingVibration();
    } else {
      _stopProcessingVibration();
    }
  }

  // Private methods
  void _setListening(bool listening) {
    _isListening = listening;
    notifyListeners();
  }

  void _setStatus(String status) {
    _currentStatus = status;
    notifyListeners();
  }

  // Vibration feedback for processing
  void _startProcessingVibration() async {
    if (await Vibration.hasVibrator() ?? false) {
      // Gentle pulsing vibration during processing
      while (_isProcessing) {
        Vibration.vibrate(duration: 200);
        await Future.delayed(const Duration(milliseconds: 800));
      }
    }
  }

  void _stopProcessingVibration() {
    // Vibration will stop automatically when _isProcessing becomes false
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }
}