import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';

import '../providers/scanner_provider.dart';
import '../providers/tts_provider.dart';
import '../providers/ai_provider.dart';
import '../utils/app_localizations.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/custom_button.dart';
import '../screens/chat_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScanning();
    });
  }

  Future<void> _startScanning() async {
    final scannerProvider = Provider.of<ScannerProvider>(context, listen: false);
    final ttsProvider = Provider.of<TTSProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context);
    
    try {
      // Announce scanning start
      await ttsProvider.speak(localizations.scanningStarted);
      
      // Start scanning with vibration feedback
      await scannerProvider.startScanning();
      
      final result = await CunningDocumentScanner.getPictures();
      
      if (result != null && result.isNotEmpty) {
        // Stop vibration
        scannerProvider.stopScanning();
        
        // Process the scanned document
        await scannerProvider.processDocument(result.first);
        
        // Announce completion
        await ttsProvider.speak(localizations.scanningCompleted);
        
        // Navigate to chat screen with extracted text
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                initialText: scannerProvider.extractedText,
              ),
            ),
          );
        }
      } else {
        // Handle cancellation
        scannerProvider.stopScanning();
        await ttsProvider.speak(localizations.scanningCancelled);
        
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      scannerProvider.stopScanning();
      await ttsProvider.speak(localizations.scanningError);
      
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    }
  }

  void _showErrorDialog(String error) {
    final localizations = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: Text(
          localizations.error,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          error,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              localizations.ok,
              style: const TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          localizations.documentScanner,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2D2D2D),
        leading: IconButton(
          onPressed: () {
            Provider.of<ScannerProvider>(context, listen: false).stopScanning();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: Consumer<ScannerProvider>(
        builder: (context, scannerProvider, child) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Scanner Icon with animation
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: scannerProvider.isScanning ? Colors.green : Colors.blue,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (scannerProvider.isScanning ? Colors.green : Colors.blue)
                              .withOpacity(0.3),
                          spreadRadius: 10,
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Icon(
                      scannerProvider.isScanning ? Icons.document_scanner : Icons.camera_alt,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Status Text
                  Text(
                    scannerProvider.isScanning
                        ? localizations.scanning
                        : scannerProvider.isProcessing
                            ? localizations.processing
                            : localizations.readyToScan,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Instruction Text
                  Text(
                    scannerProvider.isScanning
                        ? localizations.scanningInstructions
                        : scannerProvider.isProcessing
                            ? localizations.processingText
                            : localizations.tapToStartScanning,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 60),
                  
                  // Loading Indicator
                  if (scannerProvider.isScanning || scannerProvider.isProcessing)
                    const LoadingIndicator()
                  else
                    CustomButton(
                      text: localizations.startScanning,
                      icon: Icons.camera_alt,
                      onPressed: _startScanning,
                      backgroundColor: Colors.green,
                      isLarge: true,
                    ),
                  
                  const SizedBox(height: 40),
                  
                  // Progress Text
                  if (scannerProvider.statusMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[700]!),
                      ),
                      child: Text(
                        scannerProvider.statusMessage,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}