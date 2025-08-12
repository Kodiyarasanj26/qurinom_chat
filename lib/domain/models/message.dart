import 'package:flutter/foundation.dart';

@immutable
class Message {
  final String id;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final String messageType;
  final String? status;

  const Message({
    required this.id,
    required this.senderId,
    required this.content,
    required this.createdAt,
    required this.messageType,
    this.status,
  });

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: (map['id'] as String?) ?? 'unknown',
      senderId: (map['senderId'] as String?) ?? 'unknown_sender',
      content: (map['content'] as String?) ?? '',
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ?? DateTime.now(),
      messageType: (map['messageType'] as String?) ?? 'text',
      status: map['status'] as String?,
    );
  }

  Message copyWith({
    String? id,
    String? senderId,
    String? content,
    DateTime? createdAt,
    String? messageType,
    String? status,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      messageType: messageType ?? this.messageType,
      status: status ?? this.status,
    );
  }
}