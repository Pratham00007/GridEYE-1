import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/conversation_model.dart';
import '../models/message_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'doc_scanner_ai.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create conversations table
    await db.execute('''
      CREATE TABLE conversations(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        lastModified INTEGER NOT NULL,
        messageCount INTEGER NOT NULL,
        preview TEXT
      )
    ''');

    // Create messages table
    await db.execute('''
      CREATE TABLE messages(
        id TEXT PRIMARY KEY,
        conversationId TEXT NOT NULL,
        text TEXT NOT NULL,
        isUser INTEGER NOT NULL,
        timestamp INTEGER NOT NULL,
        isSystemMessage INTEGER DEFAULT 0,
        isError INTEGER DEFAULT 0,
        FOREIGN KEY (conversationId) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_messages_conversation ON messages(conversationId)');
    await db.execute('CREATE INDEX idx_conversations_modified ON conversations(lastModified DESC)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < newVersion) {
      // Add migration logic if needed
    }
  }

  // Initialize database (call this in main.dart)
  Future<void> initDatabase() async {
    await database;
  }

  // Save conversation with messages
  Future<String> saveConversation({
    required String title,
    required List<MessageModel> messages,
  }) async {
    final db = await database;
    final conversationId = DateTime.now().millisecondsSinceEpoch.toString();
    
    try {
      await db.transaction((txn) async {
        // Insert conversation
        await txn.insert('conversations', {
          'id': conversationId,
          'title': title,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
          'lastModified': DateTime.now().millisecondsSinceEpoch,
          'messageCount': messages.length,
          'preview': _generatePreview(messages),
        });

        // Insert messages
        for (final message in messages) {
          await txn.insert('messages', {
            'id': message.id,
            'conversationId': conversationId,
            'text': message.text,
            'isUser': message.isUser ? 1 : 0,
            'timestamp': message.timestamp.millisecondsSinceEpoch,
            'isSystemMessage': message.isSystemMessage ? 1 : 0,
            'isError': message.isError ? 1 : 0,
          });
        }
      });
      
      return conversationId;
    } catch (e) {
      debugPrint('Error saving conversation: $e');
      rethrow;
    }
  }

  // Get all conversations
  Future<List<ConversationModel>> getConversations() async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'conversations',
        orderBy: 'lastModified DESC',
      );

      return maps.map((map) => ConversationModel.fromJson(map)).toList();
    } catch (e) {
      debugPrint('Error getting conversations: $e');
      return [];
    }
  }

  // Get messages for a specific conversation
  Future<List<MessageModel>> getMessages(String conversationId) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'messages',
        where: 'conversationId = ?',
        whereArgs: [conversationId],
        orderBy: 'timestamp ASC',
      );

      return maps.map((map) => MessageModel.fromJson(map)).toList();
    } catch (e) {
      debugPrint('Error getting messages: $e');
      return [];
    }
  }

  // Update conversation with new messages
  Future<void> updateConversation({
    required String conversationId,
    required List<MessageModel> messages,
  }) async {
    final db = await database;
    
    try {
      await db.transaction((txn) async {
        // Update conversation metadata
        await txn.update(
          'conversations',
          {
            'lastModified': DateTime.now().millisecondsSinceEpoch,
            'messageCount': messages.length,
            'preview': _generatePreview(messages),
          },
          where: 'id = ?',
          whereArgs: [conversationId],
        );

        // Delete old messages
        await txn.delete(
          'messages',
          where: 'conversationId = ?',
          whereArgs: [conversationId],
        );

        // Insert new messages
        for (final message in messages) {
          await txn.insert('messages', {
            'id': message.id,
            'conversationId': conversationId,
            'text': message.text,
            'isUser': message.isUser ? 1 : 0,
            'timestamp': message.timestamp.millisecondsSinceEpoch,
            'isSystemMessage': message.isSystemMessage ? 1 : 0,
            'isError': message.isError ? 1 : 0,
          });
        }
      });
    } catch (e) {
      debugPrint('Error updating conversation: $e');
      rethrow;
    }
  }

  // Delete conversation and all its messages
  Future<void> deleteConversation(String conversationId) async {
    final db = await database;
    
    try {
      await db.transaction((txn) async {
        // Delete messages first (foreign key constraint)
        await txn.delete(
          'messages',
          where: 'conversationId = ?',
          whereArgs: [conversationId],
        );

        // Delete conversation
        await txn.delete(
          'conversations',
          where: 'id = ?',
          whereArgs: [conversationId],
        );
      });
    } catch (e) {
      debugPrint('Error deleting conversation: $e');
      rethrow;
    }
  }

  // Clear all conversations and messages
  Future<void> clearAllConversations() async {
    final db = await database;
    
    try {
      await db.transaction((txn) async {
        await txn.delete('messages');
        await txn.delete('conversations');
      });
    } catch (e) {
      debugPrint('Error clearing all conversations: $e');
      rethrow;
    }
  }

  // Get conversation count
  Future<int> getConversationCount() async {
    final db = await database;
    
    try {
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM conversations');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      debugPrint('Error getting conversation count: $e');
      return 0;
    }
  }

  // Search conversations by title
  Future<List<ConversationModel>> searchConversations(String query) async {
    final db = await database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'conversations',
        where: 'title LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'lastModified DESC',
      );

      return maps.map((map) => ConversationModel.fromJson(map)).toList();
    } catch (e) {
      debugPrint('Error searching conversations: $e');
      return [];
    }
  }

  // Generate preview text from messages
  String? _generatePreview(List<MessageModel> messages) {
    if (messages.isEmpty) return null;
    
    // Find first non-system message
    final firstMessage = messages.firstWhere(
      (msg) => !msg.isSystemMessage,
      orElse: () => messages.first,
    );
    
    final text = firstMessage.text;
    return text.length > 100 ? '${text.substring(0, 100)}...' : text;
  }

  // Database maintenance
  Future<void> vacuum() async {
    final db = await database;
    try {
      await db.execute('VACUUM');
    } catch (e) {
      debugPrint('Error running VACUUM: $e');
    }
  }

  // Close database
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}