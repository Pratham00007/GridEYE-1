import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _languageCode = 'en';
  Locale _locale = const Locale('en', 'US');

  // Getters
  String get languageCode => _languageCode;
  Locale get locale => _locale;

  LanguageProvider() {
    _loadLanguage();
  }

  // Load saved language preference
  void _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _languageCode = prefs.getString('language_code') ?? 'en';
      _updateLocale();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load language preference: $e');
    }
  }

  // Set language
  Future<void> setLanguage(String languageCode) async {
    if (_languageCode == languageCode) return;

    _languageCode = languageCode;
    _updateLocale();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', languageCode);
    } catch (e) {
      debugPrint('Failed to save language preference: $e');
    }

    notifyListeners();
  }

  // Update locale based on language code
  void _updateLocale() {
    switch (_languageCode) {
      case 'hi':
        _locale = const Locale('hi', 'IN');
        break;
      case 'en':
      default:
        _locale = const Locale('en', 'US');
        break;
    }
  }

  // Get language name
  String getLanguageName() {
    switch (_languageCode) {
      case 'hi':
        return 'हिंदी';
      case 'en':
      default:
        return 'English';
    }
  }

  // Check if current language is RTL
  bool get isRTL => _languageCode == 'ar' || _languageCode == 'he';

  // Get available languages
  List<Map<String, String>> get availableLanguages => [
    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'nativeName': 'हिंदी'},
  ];
}