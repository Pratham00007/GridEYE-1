import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:vibration/vibration.dart';

import '../models/message_model.dart';

class AIProvider extends ChangeNotifier {
  // Replace with your real API key (or load from secure storage)
  static const String _apiKey =
      'AIzaSyBL0p7-gA-Az_fOmSz8UfZ0o_tYe5webg4';

  // Gemini REST endpoint
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  final List<MessageModel> _messages = [];
  bool _isLoading = false;
  String _currentDocumentContext = '';

  // Getters
  List<MessageModel> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String get currentDocumentContext => _currentDocumentContext;

  AIProvider();

  /// Summarize extracted text from a scanned document
  Future<void> summarizeText(String extractedText) async {
    if (extractedText.isEmpty) return;
    _currentDocumentContext = extractedText;
    _setLoading(true);

    try {
      _startProcessingVibration();

      final prompt = '''
Please provide a clear and concise summary of the following document text.
Focus on the main points and key information that would be most helpful for someone who cannot see the document:

$extractedText

Provide the summary in a conversational tone as if speaking to someone.
''';

      final aiText = await _generateContent(prompt);

      // System context message
      _messages.add(MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: 'Document scanned successfully. Here\'s what I found:',
        isUser: false,
        timestamp: DateTime.now(),
        isSystemMessage: true,
      ));

      // AI summary message
      _messages.add(MessageModel(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        text: aiText,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('AI Summary Error: $e');
      _messages.add(MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text:
            'Sorry, I encountered an error while analyzing the document. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      ));
    } finally {
      _setLoading(false);
      _stopProcessingVibration();
      notifyListeners();
    }
  }

  /// Send a user message and get an AI response (with optional document context)
  Future<void> sendMessage(String userMessage) async {
    if (userMessage.trim().isEmpty) return;

    final userMsg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    notifyListeners();

    _setLoading(true);

    try {
      _startProcessingVibration();

      String prompt = userMessage;
      if (_currentDocumentContext.isNotEmpty) {
        prompt = '''
Context: I have scanned a document with the following text:
"$_currentDocumentContext"

User Question: $userMessage

Please answer the user's question based on the document context if relevant,
or provide a helpful general response if the question is not related to the document.
Keep your response conversational and clear.
''';
      }

      final aiText = await _generateContent(prompt);

      _messages.add(MessageModel(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        text: aiText,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('AI Response Error: $e');
      _messages.add(MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text:
            'Sorry, I encountered an error while processing your request. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      ));
    } finally {
      _setLoading(false);
      _stopProcessingVibration();
      notifyListeners();
    }
  }

  /// Internal: calls Gemini REST API with the given prompt
  Future<String> _generateContent(String prompt) async {
    final payload = {
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ]
    };

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': _apiKey,
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Gemini request failed [${response.statusCode}]: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) {
      throw Exception('No candidates in Gemini response');
    }

    final content = (candidates[0]['content'] ?? {}) as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>? ?? [];
    if (parts.isEmpty) {
      throw Exception('No parts in Gemini candidate content');
    }

    final text = parts[0]['text'] as String?;
    if (text == null || text.isEmpty) {
      throw Exception('Empty text in Gemini response part');
    }
    return text;
  }

  /// Replace the current message list (e.g. when loading history)
  void setMessages(List<MessageModel> messages) {
    _messages.clear();
    _messages.addAll(messages);
    notifyListeners();
  }

  /// Clear all messages and reset context
  void clearConversation() {
    _messages.clear();
    _currentDocumentContext = '';
    notifyListeners();
  }

  /// A brief summary of the first user message (for display in conversation list)
  String getConversationSummary() {
    if (_messages.isEmpty) return 'Empty conversation';

    final firstUser = _messages.firstWhere(
      (msg) => msg.isUser,
      orElse: () => _messages.first,
    );
    final txt = firstUser.text;
    return txt.length > 50 ? '${txt.substring(0, 50)}...' : txt;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _startProcessingVibration() async {
    if (await Vibration.hasVibrator() ?? false) {
      while (_isLoading) {
        Vibration.vibrate(duration: 100);
        await Future.delayed(const Duration(milliseconds: 500));
        if (!_isLoading) break;
        Vibration.vibrate(duration: 100);
        await Future.delayed(const Duration(milliseconds: 1500));
      }
    }
  }

  void _stopProcessingVibration() {
    // no-op: vibration stops when _isLoading becomes false
  }

  /// Look up a message by its unique ID
  MessageModel? getMessageById(String id) {
    try {
      return _messages.firstWhere((msg) => msg.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Remove a message (by ID) from the thread
  void deleteMessage(String messageId) {
    _messages.removeWhere((msg) => msg.id == messageId);
    notifyListeners();
  }

  /// Regenerate the AI response for a given message ID
  Future<void> regenerateResponse(String messageId) async {
    final index = _messages.indexWhere((msg) => msg.id == messageId);
    if (index <= 0) return;

    final previous = _messages[index - 1];
    if (!previous.isUser) return;

    // Remove the old AI response
    _messages.removeAt(index);
    notifyListeners();

    // Re-send the user prompt
    await sendMessage(previous.text);
  }
}