import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../providers/tts_provider.dart';
import '../utils/app_localizations.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final VoidCallback? onMessageUpdate;

  const MessageBubble({
    super.key,
    required this.message,
    this.onMessageUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isUser = message.isUser;
    
    return Semantics(
      label: '${isUser ? 'You' : 'AI Assistant'}: ${message.text}',
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) _buildAvatar(false),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMessageContent(context, localizations),
            ),
            const SizedBox(width: 8),
            if (isUser) _buildAvatar(true),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(bool isUser) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isUser ? Colors.blue : Colors.green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (isUser ? Colors.blue : Colors.green).withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Icon(
        isUser ? Icons.person : Icons.smart_toy,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, AppLocalizations localizations) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      decoration: BoxDecoration(
        color: _getMessageColor(),
        borderRadius: _getBorderRadius(),
        border: message.isError
            ? Border.all(color: Colors.red.withOpacity(0.5))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Message header
          if (message.isSystemMessage || message.isError)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: message.isError
                    ? Colors.red.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    message.isError ? Icons.error_outline : Icons.info_outline,
                    size: 16,
                    color: message.isError ? Colors.red : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    message.isError ? localizations.error : 'System',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: message.isError ? Colors.red : Colors.blue,
                    ),
                  ),
                ],
              ),
            ),

          // Message content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.text,
                  style: TextStyle(
                    color: _getTextColor(),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Message footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: _getTextColor().withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                    
                    // TTS Controls for AI messages
                    if (!message.isUser && !message.isSystemMessage && !message.isError)
                      Consumer<TTSProvider>(
                        builder: (context, ttsProvider, child) {
                          final isSpeaking = ttsProvider.currentlySpeaking == message.text;
                          
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _speakMessage(context),
                                icon: Icon(
                                  isSpeaking && ttsProvider.isPlaying
                                      ? Icons.volume_up
                                      : Icons.volume_off,
                                  size: 18,
                                ),
                                color: _getTextColor().withOpacity(0.7),
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                padding: const EdgeInsets.all(8),
                                tooltip: isSpeaking && ttsProvider.isPlaying
                                    ? localizations.stop
                                    : localizations.play,
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getMessageColor() {
    if (message.isError) {
      return const Color(0xFF4A1A1A); // Dark red background
    } else if (message.isSystemMessage) {
      return const Color(0xFF1A3A4A); // Dark blue background
    } else if (message.isUser) {
      return const Color(0xFF2D5AA0); // Blue for user
    } else {
      return const Color(0xFF2D4A2D); // Dark green for AI
    }
  }

  Color _getTextColor() {
    return Colors.white;
  }

  BorderRadius _getBorderRadius() {
    if (message.isUser) {
      return const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(4),
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      );
    } else {
      return const BorderRadius.only(
        topLeft: Radius.circular(4),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      );
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  void _speakMessage(BuildContext context) {
    final ttsProvider = Provider.of<TTSProvider>(context, listen: false);
    
    if (ttsProvider.currentlySpeaking == message.text && ttsProvider.isPlaying) {
      ttsProvider.stop();
    } else {
      ttsProvider.speak(message.text);
    }
  }
}