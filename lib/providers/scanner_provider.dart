import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:vibration/vibration.dart';

class ScannerProvider extends ChangeNotifier {
  bool _isScanning = false;
  bool _isProcessing = false;
  String _extractedText = '';
  String _statusMessage = '';

  // Getters
  bool get isScanning => _isScanning;
  bool get isProcessing => _isProcessing;
  String get extractedText => _extractedText;
  String get statusMessage => _statusMessage;

  // Start scanning with vibration feedback
  Future<void> startScanning() async {
    _isScanning = true;
    _statusMessage = 'Position document within the frame';
    notifyListeners();

    // Start continuous vibration feedback
    _startScanningVibration();
  }

  // Stop scanning
  void stopScanning() {
    _isScanning = false;
    _statusMessage = '';
    notifyListeners();
  }

  // Process scanned document
  Future<void> processDocument(String imagePath) async {
    _isProcessing = true;
    _statusMessage = 'Extracting text from document...';
    notifyListeners();

    try {
      // Initialize text recognizer
      final textRecognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );

      // Process image
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      // Extract text
      _extractedText = recognizedText.text;
      
      if (_extractedText.isEmpty) {
        throw Exception('No text found in the document');
      }

      _statusMessage = 'Text extracted successfully';
      
      // Success vibration
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 100, 100, 100], intensities: [0, 255, 0, 255]);
      }

      // Close text recognizer
      textRecognizer.close();
      
      // Clean up temporary file
      try {
        await File(imagePath).delete();
      } catch (e) {
        debugPrint('Failed to delete temporary file: $e');
      }

    } catch (e) {
      _statusMessage = 'Error: ${e.toString()}';
      
      // Error vibration
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 500], intensities: [0, 255]);
      }
      
      rethrow;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Get preview of extracted text
  String getTextPreview({int maxLength = 100}) {
    if (_extractedText.isEmpty) return '';
    
    return _extractedText.length > maxLength
        ? '${_extractedText.substring(0, maxLength)}...'
        : _extractedText;
  }

  // Clear extracted text
  void clearText() {
    _extractedText = '';
    _statusMessage = '';
    notifyListeners();
  }

  // Private method for scanning vibration
  void _startScanningVibration() async {
    if (await Vibration.hasVibrator() ?? false) {
      // Continuous gentle vibration pattern while scanning
      while (_isScanning) {
        Vibration.vibrate(duration: 50);
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  // Validate extracted text
  bool hasValidText() {
    return _extractedText.trim().isNotEmpty && _extractedText.length > 10;
  }

  // Get word count
  int getWordCount() {
    if (_extractedText.isEmpty) return 0;
    return _extractedText.trim().split(RegExp(r'\s+')).length;
  }

  // Get character count
  int getCharacterCount() {
    return _extractedText.length;
  }
}