import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // App General
  String get appTitle => _localizedValues[locale.languageCode]!['app_title']!;
  String get appSubtitle => _localizedValues[locale.languageCode]!['app_subtitle']!;
  String get appDescription => _localizedValues[locale.languageCode]!['app_description']!;
  String get version => _localizedValues[locale.languageCode]!['version']!;

  // Home Screen
  String get welcomeMessage => _localizedValues[locale.languageCode]!['welcome_message']!;
  String get scanDocument => _localizedValues[locale.languageCode]!['scan_document']!;
  String get voiceQuery => _localizedValues[locale.languageCode]!['voice_query']!;
  String get instructions => _localizedValues[locale.languageCode]!['instructions']!;
  String get volumeButtonHint => _localizedValues[locale.languageCode]!['volume_button_hint']!;

  // Scanner
  String get documentScanner => _localizedValues[locale.languageCode]!['document_scanner']!;
  String get scanning => _localizedValues[locale.languageCode]!['scanning']!;
  String get processing => _localizedValues[locale.languageCode]!['processing']!;
  String get readyToScan => _localizedValues[locale.languageCode]!['ready_to_scan']!;
  String get scanningInstructions => _localizedValues[locale.languageCode]!['scanning_instructions']!;
  String get processingText => _localizedValues[locale.languageCode]!['processing_text']!;
  String get tapToStartScanning => _localizedValues[locale.languageCode]!['tap_to_start_scanning']!;
  String get startScanning => _localizedValues[locale.languageCode]!['start_scanning']!;
  String get scanningStarted => _localizedValues[locale.languageCode]!['scanning_started']!;
  String get scanningCompleted => _localizedValues[locale.languageCode]!['scanning_completed']!;
  String get scanningCancelled => _localizedValues[locale.languageCode]!['scanning_cancelled']!;
  String get scanningError => _localizedValues[locale.languageCode]!['scanning_error']!;

  // AI Assistant
  String get aiAssistant => _localizedValues[locale.languageCode]!['ai_assistant']!;
  String get askQuestion => _localizedValues[locale.languageCode]!['ask_question']!;
  String get listening => _localizedValues[locale.languageCode]!['listening']!;

  // Settings
  String get settings => _localizedValues[locale.languageCode]!['settings']!;
  String get language => _localizedValues[locale.languageCode]!['language']!;
  String get selectLanguage => _localizedValues[locale.languageCode]!['select_language']!;
  String get voiceSettings => _localizedValues[locale.languageCode]!['voice_settings']!;
  String get voiceSpeed => _localizedValues[locale.languageCode]!['voice_speed']!;
  String get voicePitch => _localizedValues[locale.languageCode]!['voice_pitch']!;
  String get adjustPitch => _localizedValues[locale.languageCode]!['adjust_pitch']!;
  String get testVoice => _localizedValues[locale.languageCode]!['test_voice']!;
  String get testVoiceSettings => _localizedValues[locale.languageCode]!['test_voice_settings']!;
  String get voiceTestMessage => _localizedValues[locale.languageCode]!['voice_test_message']!;

  // History
  String get history => _localizedValues[locale.languageCode]!['history']!;
  String get noHistory => _localizedValues[locale.languageCode]!['no_history']!;
  String get noHistorySubtitle => _localizedValues[locale.languageCode]!['no_history_subtitle']!;
  String get deleteConversation => _localizedValues[locale.languageCode]!['delete_conversation']!;
  String get deleteConversationConfirm => _localizedValues[locale.languageCode]!['delete_conversation_confirm']!;
  String get clearHistory => _localizedValues[locale.languageCode]!['clear_history']!;
  String get clearHistoryConfirm => _localizedValues[locale.languageCode]!['clear_history_confirm']!;
  String get conversationSaved => _localizedValues[locale.languageCode]!['conversation_saved']!;
  String get saveConversation => _localizedValues[locale.languageCode]!['save_conversation']!;

  // Common
  String get ok => _localizedValues[locale.languageCode]!['ok']!;
  String get cancel => _localizedValues[locale.languageCode]!['cancel']!;
  String get delete => _localizedValues[locale.languageCode]!['delete']!;
  String get clear => _localizedValues[locale.languageCode]!['clear']!;
  String get error => _localizedValues[locale.languageCode]!['error']!;
  String get play => _localizedValues[locale.languageCode]!['play']!;
  String get pause => _localizedValues[locale.languageCode]!['pause']!;
  String get stop => _localizedValues[locale.languageCode]!['stop']!;

  // Localized values map
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App General
      'app_title': 'Document Scanner AI',
      'app_subtitle': 'AI-powered document assistance for the visually impaired',
      'app_description': 'Scan documents, extract text, and get AI-powered assistance with voice support.',
      'version': 'Version',

      // Home Screen
      'welcome_message': 'Welcome to Document Scanner AI. Your intelligent reading assistant.',
      'scan_document': 'Scan Document',
      'voice_query': 'Voice Query',
      'instructions': 'Instructions',
      'volume_button_hint': 'Press volume buttons twice for voice input',

      // Scanner
      'document_scanner': 'Document Scanner',
      'scanning': 'Scanning...',
      'processing': 'Processing...',
      'ready_to_scan': 'Ready to Scan',
      'scanning_instructions': 'Hold your device steady and ensure good lighting',
      'processing_text': 'Extracting text from the document',
      'tap_to_start_scanning': 'Tap to start scanning your document',
      'start_scanning': 'Start Scanning',
      'scanning_started': 'Scanning started. Position your document in the frame.',
      'scanning_completed': 'Document scanned successfully. Processing text.',
      'scanning_cancelled': 'Scanning was cancelled.',
      'scanning_error': 'An error occurred while scanning.',

      // AI Assistant
      'ai_assistant': 'AI Assistant',
      'ask_question': 'Ask Question',
      'listening': 'Listening...',

      // Settings
      'settings': 'Settings',
      'language': 'Language',
      'select_language': 'Select Language',
      'voice_settings': 'Voice Settings',
      'voice_speed': 'Speech Speed',
      'voice_pitch': 'Voice Pitch',
      'adjust_pitch': 'Adjust voice pitch',
      'test_voice': 'Test Voice',
      'test_voice_settings': 'Test current voice settings',
      'voice_test_message': 'This is a test of the current voice settings.',

      // History
      'history': 'History',
      'no_history': 'No History',
      'no_history_subtitle': 'Your conversation history will appear here',
      'delete_conversation': 'Delete Conversation',
      'delete_conversation_confirm': 'Are you sure you want to delete this conversation?',
      'clear_history': 'Clear History',
      'clear_history_confirm': 'Are you sure you want to clear all conversation history?',
      'conversation_saved': 'Conversation saved successfully',
      'save_conversation': 'Save Conversation',

      // Common
      'ok': 'OK',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'clear': 'Clear',
      'error': 'Error',
      'play': 'Play',
      'pause': 'Pause',
      'stop': 'Stop',
    },
    'hi': {
      // App General
      'app_title': 'डॉक्यूमेंट स्कैनर AI',
      'app_subtitle': 'दृष्टिबाधित लोगों के लिए AI-संचालित दस्तावेज़ सहायता',
      'app_description': 'दस्तावेज़ स्कैन करें, टेक्स्ट निकालें, और आवाज़ सहायता के साथ AI-संचालित सहायता प्राप्त करें।',
      'version': 'संस्करण',

      // Home Screen
      'welcome_message': 'डॉक्यूमेंट स्कैनर AI में आपका स्वागत है। आपका बुद्धिमान पठन सहायक।',
      'scan_document': 'दस्तावेज़ स्कैन करें',
      'voice_query': 'आवाज़ प्रश्न',
      'instructions': 'निर्देश',
      'volume_button_hint': 'आवाज़ इनपुट के लिए वॉल्यूम बटन दो बार दबाएं',

      // Scanner
      'document_scanner': 'दस्तावेज़ स्कैनर',
      'scanning': 'स्कैन कर रहे हैं...',
      'processing': 'प्रसंस्करण...',
      'ready_to_scan': 'स्कैन के लिए तैयार',
      'scanning_instructions': 'अपना डिवाइस स्थिर रखें और अच्छी रोशनी सुनिश्चित करें',
      'processing_text': 'दस्तावेज़ से टेक्स्ट निकाल रहे हैं',
      'tap_to_start_scanning': 'अपने दस्तावेज़ को स्कैन करना शुरू करने के लिए टैप करें',
      'start_scanning': 'स्कैनिंग शुरू करें',
      'scanning_started': 'स्कैनिंग शुरू हो गई। अपने दस्तावेज़ को फ्रेम में रखें।',
      'scanning_completed': 'दस्तावेज़ सफलतापूर्वक स्कैन हो गया। टेक्स्ट प्रसंस्करण।',
      'scanning_cancelled': 'स्कैनिंग रद्द कर दी गई।',
      'scanning_error': 'स्कैनिंग के दौरान एक त्रुटि हुई।',

      // AI Assistant
      'ai_assistant': 'AI सहायक',
      'ask_question': 'प्रश्न पूछें',
      'listening': 'सुन रहे हैं...',

      // Settings
      'settings': 'सेटिंग्स',
      'language': 'भाषा',
      'select_language': 'भाषा चुनें',
      'voice_settings': 'आवाज़ सेटिंग्स',
      'voice_speed': 'बोलने की गति',
      'voice_pitch': 'आवाज़ की पिच',
      'adjust_pitch': 'आवाज़ की पिच समायोजित करें',
      'test_voice': 'आवाज़ परीक्षण',
      'test_voice_settings': 'वर्तमान आवाज़ सेटिंग्स का परीक्षण करें',
      'voice_test_message': 'यह वर्तमान आवाज़ सेटिंग्स का एक परीक्षण है।',

      // History
      'history': 'इतिहास',
      'no_history': 'कोई इतिहास नहीं',
      'no_history_subtitle': 'आपका बातचीत का इतिहास यहाँ दिखाई देगा',
      'delete_conversation': 'बातचीत हटाएं',
      'delete_conversation_confirm': 'क्या आप वाकई इस बातचीत को हटाना चाहते हैं?',
      'clear_history': 'इतिहास साफ़ करें',
      'clear_history_confirm': 'क्या आप वाकई सारा बातचीत का इतिहास साफ़ करना चाहते हैं?',
      'conversation_saved': 'बातचीत सफलतापूर्वक सेव हो गई',
      'save_conversation': 'बातचीत सेव करें',

      // Common
      'ok': 'ठीक है',
      'cancel': 'रद्द करें',
      'delete': 'हटाएं',
      'clear': 'साफ़ करें',
      'error': 'त्रुटि',
      'play': 'चलाएं',
      'pause': 'रोकें',
      'stop': 'बंद करें',
    },
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hi'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}