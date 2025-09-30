import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:volume_controller/volume_controller.dart';

import '../providers/app_provider.dart';
import '../providers/scanner_provider.dart';
import '../providers/tts_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_localizations.dart';
import '../widgets/custom_button.dart';
import '../widgets/loading_indicator.dart';
import '../screens/settings_screen.dart';
import '../screens/history_screen.dart';
import '../screens/scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _volumePressCount = 0;
  DateTime? _lastVolumePress;

  @override
  void initState() {
    super.initState();
    _initializeVolumeController();
    _welcomeMessage();
  }

  void _initializeVolumeController() {
    VolumeController().listener((volume) {
      _handleVolumePress();
    });
  }

  void _welcomeMessage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tts = Provider.of<TTSProvider>(context, listen: false);
      final localizations = AppLocalizations.of(context);
      tts.speak(localizations.welcomeMessage);
    });
  }

  void _handleVolumePress() {
    final now = DateTime.now();
    
    if (_lastVolumePress == null || 
        now.difference(_lastVolumePress!).inMilliseconds > 1000) {
      _volumePressCount = 1;
    } else {
      _volumePressCount++;
    }
    
    _lastVolumePress = now;
    
    if (_volumePressCount >= 2) {
      _startVoiceQuery();
      _volumePressCount = 0;
    }
  }

  void _startVoiceQuery() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.startListening();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          localizations.appTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
            icon: const Icon(Icons.history, color: Colors.white, size: 28),
            tooltip: localizations.history,
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            tooltip: localizations.settings,
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo/Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        spreadRadius: 10,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.document_scanner,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // App Title
                Text(
                  localizations.appTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 16),
                
                // Subtitle
                Text(
                  localizations.appSubtitle,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 60),
                
                // Main Action Button
                CustomButton(
                  text: localizations.scanDocument,
                  icon: Icons.camera_alt,
                  onPressed: appProvider.isProcessing ? null : _scanDocument,
                  isLarge: true,
                ),
                
                const SizedBox(height: 30),
                
                // Voice Query Button
                CustomButton(
                  text: localizations.voiceQuery,
                  icon: Icons.mic,
                  onPressed: appProvider.isProcessing ? null : _startVoiceQuery,
                  backgroundColor: Colors.green,
                ),
                
                const SizedBox(height: 40),
                
                // Status Text
                if (appProvider.isProcessing)
                  Column(
                    children: [
                      const LoadingIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        appProvider.currentStatus,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                
                // Instructions
                if (!appProvider.isProcessing)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[700]!),
                    ),
                    child: Column(
                      children: [
                        Text(
                          localizations.instructions,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          localizations.volumeButtonHint,
                          style: TextStyle(
                            color: Colors.grey[400],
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
        },
      ),
    );
  }

  void _scanDocument() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
  }

  @override
  void dispose() {
    VolumeController().removeListener();
    super.dispose();
  }
}