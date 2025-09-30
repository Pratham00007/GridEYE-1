import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/ai_provider.dart';
import '../providers/tts_provider.dart';
import '../providers/app_provider.dart';
import '../providers/history_provider.dart';
import '../utils/app_localizations.dart';
import '../widgets/message_bubble.dart';
import '../widgets/audio_controls.dart';
import '../widgets/custom_button.dart';

class ChatScreen extends StatefulWidget {
  final String initialText;
  final String? conversationId;

  const ChatScreen({
    super.key,
    required this.initialText,
    this.conversationId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isFirstMessage = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChat();
    });
  }

  void _initializeChat() async {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
    
    if (widget.conversationId != null) {
      // Load existing conversation
      await historyProvider.loadConversation(widget.conversationId!);
      aiProvider.setMessages(historyProvider.currentMessages);
    } else if (_isFirstMessage && widget.initialText.isNotEmpty) {
      // Process initial scanned text
      await aiProvider.summarizeText(widget.initialText);
      _isFirstMessage = false;
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          localizations.aiAssistant,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2D2D2D),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: _saveConversation,
            icon: const Icon(Icons.save, color: Colors.white),
            tooltip: localizations.saveConversation,
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: Consumer<AIProvider>(
              builder: (context, aiProvider, child) {
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: aiProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = aiProvider.messages[index];
                    return MessageBubble(
                      message: message,
                      onMessageUpdate: _scrollToBottom,
                    );
                  },
                );
              },
            ),
          ),
          
          // Audio Controls
          Consumer<TTSProvider>(
            builder: (context, ttsProvider, child) {
              if (ttsProvider.currentlySpeaking.isNotEmpty) {
                return AudioControls(
                  text: ttsProvider.currentlySpeaking,
                  isPlaying: ttsProvider.isPlaying,
                  onPlayPause: ttsProvider.togglePlayback,
                  onStop: ttsProvider.stop,
                );
              }
              return const SizedBox.shrink();
            },
          ),
          
          // Input Controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  offset: const Offset(0, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Consumer2<AIProvider, AppProvider>(
              builder: (context, aiProvider, appProvider, child) {
                return Row(
                  children: [
                    // Voice Input Button
                    Expanded(
                      child: CustomButton(
                        text: appProvider.isListening
                            ? localizations.listening
                            : localizations.askQuestion,
                        icon: appProvider.isListening ? Icons.mic : Icons.mic_none,
                        onPressed: aiProvider.isLoading || appProvider.isListening
                            ? null
                            : _startVoiceInput,
                        backgroundColor: appProvider.isListening
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _startVoiceInput() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    final ttsProvider = Provider.of<TTSProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context);
    
    try {
      // Stop any current TTS
      await ttsProvider.stop();
      
      // Start listening
      final query = await appProvider.startListening();
      
      if (query.isNotEmpty) {
        // Send query to AI
        await aiProvider.sendMessage(query);
        _scrollToBottom();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${localizations.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _saveConversation() async {
    final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context);
    
    try {
      await historyProvider.saveConversation(
        messages: aiProvider.messages,
        title: _generateConversationTitle(),
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.conversationSaved),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${localizations.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _generateConversationTitle() {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    if (aiProvider.messages.isNotEmpty) {
      final firstUserMessage = aiProvider.messages
          .firstWhere((m) => m.isUser, orElse: () => aiProvider.messages.first);
      return firstUserMessage.text.length > 30
          ? '${firstUserMessage.text.substring(0, 30)}...'
          : firstUserMessage.text;
    }
    return 'New Conversation';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}