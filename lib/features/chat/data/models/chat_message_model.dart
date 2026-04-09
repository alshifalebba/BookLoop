import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  const ChatMessageModel({
    required super.id,
    required super.senderId,
    required super.senderName,
    super.senderPhotoUrl,
    required super.message,
    required super.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json, String id) {
    return ChatMessageModel(
      id: id,
      senderId: json['senderId'] as String? ?? 'system',
      senderName: json['senderName'] as String? ?? 'Anonymous',
      senderPhotoUrl: json['senderPhotoUrl'] as String?,
      message: json['message'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(), // Use server time for consistency
    };
  }
}
