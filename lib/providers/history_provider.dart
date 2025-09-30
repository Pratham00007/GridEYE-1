import 'package:flutter/foundation.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../services/database_service.dart';

class HistoryProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<ConversationModel> _conversations = [];
  List<MessageModel> _currentMessages = [];
  bool _isLoading = false;

  // Getters
  List<ConversationModel> get conversations => List.unmodifiable(_conversations);
  List<MessageModel> get currentMessages => List.unmodifiable(_currentMessages);
  bool get isLoading => _isLoading;

  // Load all conversations
  Future<void> loadConversations() async {
    _isLoading = true;
    notifyListeners();

    try {
      _conversations = await _databaseService.getConversations();
    } catch (e) {
      debugPrint('Failed to load conversations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save new conversation
  Future<String> saveConversation({
    required List<MessageModel> messages,
    required String title,
  }) async {
    try {
      final conversationId = await _databaseService.saveConversation(
        title: title,
        messages: messages,
      );
      
      // Refresh conversations list
      await loadConversations();
      
      return conversationId;
    } catch (e) {
      debugPrint('Failed to save conversation: $e');
      rethrow;
    }
  }

  // Load specific conversation
  Future<void> loadConversation(String conversationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentMessages = await _databaseService.getMessages(conversationId);
    } catch (e) {
      debugPrint('Failed to load conversation: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update conversation
  Future<void> updateConversation({
    required String conversationId,
    required List<MessageModel> messages,
  }) async {
    try {
      await _databaseService.updateConversation(
        conversationId: conversationId,
        messages: messages,
      );
      
      // Refresh conversations list
      await loadConversations();
    } catch (e) {
      debugPrint('Failed to update conversation: $e');
      rethrow;
    }
  }

  // Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      await _databaseService.deleteConversation(conversationId);
      
      // Remove from local list
      _conversations.removeWhere((conv) => conv.id == conversationId);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete conversation: $e');
      rethrow;
    }
  }

  // Clear all history
  Future<void> clearHistory() async {
    try {
      await _databaseService.clearAllConversations();
      _conversations.clear();
      _currentMessages.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to clear history: $e');
      rethrow;
    }
  }

  // Search conversations
  List<ConversationModel> searchConversations(String query) {
    if (query.trim().isEmpty) return _conversations;
    
    final lowercaseQuery = query.toLowerCase();
    return _conversations.where((conversation) =>
      conversation.title.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  // Get conversation by ID
  ConversationModel? getConversationById(String id) {
    try {
      return _conversations.firstWhere((conv) => conv.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get recent conversations (last 10)
  List<ConversationModel> getRecentConversations() {
    final sortedConversations = List<ConversationModel>.from(_conversations);
    sortedConversations.sort((a, b) => b.lastModified.compareTo(a.lastModified));
    return sortedConversations.take(10).toList();
  }

  // Export conversation as text
  String exportConversationAsText(String conversationId) {
    final conversation = getConversationById(conversationId);
    if (conversation == null) return '';

    final buffer = StringBuffer();
    buffer.writeln('Conversation: ${conversation.title}');
    buffer.writeln('Date: ${conversation.createdAt.toString()}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    for (final message in _currentMessages) {
      final sender = message.isUser ? 'User' : 'AI Assistant';
      buffer.writeln('[$sender]: ${message.text}');
      buffer.writeln();
    }

    return buffer.toString();
  }

  // Get statistics
  Map<String, int> getStatistics() {
    return {
      'totalConversations': _conversations.length,
      'totalMessages': _currentMessages.length,
      'averageMessagesPerConversation': _conversations.isEmpty 
          ? 0 
          : (_currentMessages.length / _conversations.length).round(),
    };
  }
}