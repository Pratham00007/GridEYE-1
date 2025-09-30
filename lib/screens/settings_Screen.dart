import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../providers/tts_provider.dart';
import '../utils/app_localizations.dart';
import '../widgets/setting_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          localizations.settings,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2D2D2D),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language Settings
          SettingTile(
            title: localizations.language,
            subtitle: localizations.selectLanguage,
            icon: Icons.language,
            onTap: () => _showLanguageDialog(context),
          ),
          
          const SizedBox(height: 16),
          
          // Voice Settings
          Consumer<TTSProvider>(
            builder: (context, ttsProvider, child) {
              return Column(
                children: [
                  SettingTile(
                    title: localizations.voiceSettings,
                    subtitle: localizations.voiceSpeed,
                    icon: Icons.record_voice_over,
                    trailing: Slider(
                      value: ttsProvider.speechRate,
                      min: 0.1,
                      max: 1.0,
                      divisions: 9,
                      label: '${(ttsProvider.speechRate * 100).round()}%',
                      onChanged: (value) => ttsProvider.setSpeechRate(value),
                      activeColor: Colors.blue,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  SettingTile(
                    title: localizations.voicePitch,
                    subtitle: localizations.adjustPitch,
                    icon: Icons.tune,
                    trailing: Slider(
                      value: ttsProvider.pitch,
                      min: 0.5,
                      max: 2.0,
                      divisions: 15,
                      label: '${(ttsProvider.pitch * 100).round()}%',
                      onChanged: (value) => ttsProvider.setPitch(value),
                      activeColor: Colors.blue,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  SettingTile(
                    title: localizations.testVoice,
                    subtitle: localizations.testVoiceSettings,
                    icon: Icons.play_arrow,
                    onTap: () => _testVoice(context, ttsProvider),
                  ),
                ],
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // App Information
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[700]!),
            ),
            child: Column(
              children: [
                Text(
                  localizations.appTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.version + ' 1.0.0',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localizations.appDescription,
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: Text(
          localizations.selectLanguage,
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text(
                'English',
                style: TextStyle(color: Colors.white),
              ),
              leading: Radio<String>(
                value: 'en',
                groupValue: languageProvider.languageCode,
                onChanged: (value) {
                  languageProvider.setLanguage('en');
                  Navigator.pop(context);
                },
                activeColor: Colors.blue,
              ),
            ),
            ListTile(
              title: const Text(
                'हिंदी (Hindi)',
                style: TextStyle(color: Colors.white),
              ),
              leading: Radio<String>(
                value: 'hi',
                groupValue: languageProvider.languageCode,
                onChanged: (value) {
                  languageProvider.setLanguage('hi');
                  Navigator.pop(context);
                },
                activeColor: Colors.blue,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              localizations.cancel,
              style: const TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  void _testVoice(BuildContext context, TTSProvider ttsProvider) {
    final localizations = AppLocalizations.of(context);
    ttsProvider.speak(localizations.voiceTestMessage);
  }
}