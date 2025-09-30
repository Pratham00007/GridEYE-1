class MessageModel {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isSystemMessage;
  final bool isError;

  MessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isSystemMessage = false,
    this.isError = false,
  });

  // Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser ? 1 : 0,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isSystemMessage': isSystemMessage ? 1 : 0,
      'isError': isError ? 1 : 0,
    };
  }

  // Create from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      text: json['text'] as String,
      isUser: json['isUser'] == 1,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isSystemMessage: json['isSystemMessage'] == 1,
      isError: json['isError'] == 1,
    );
  }

  // Create copy with modifications
  MessageModel copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    bool? isSystemMessage,
    bool? isError,
  }) {
    return MessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      isSystemMessage: isSystemMessage ?? this.isSystemMessage,
      isError: isError ?? this.isError,
    );
  }

  @override
  String toString() {
    return 'MessageModel(id: $id, text: $text, isUser: $isUser, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MessageModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}