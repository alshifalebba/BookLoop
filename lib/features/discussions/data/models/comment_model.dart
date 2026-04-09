import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/comment_entity.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.userId,
    required super.username,
    required super.message,
    required super.createdAt,
  });

  factory CommentModel.fromFirestore(Map<String, dynamic> json, String id) {
    return CommentModel(
      id: id,
      userId: json['userId'] ?? '',
      username: json['username'] ?? 'Anonymous',
      message: json['message'] ?? '',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'username': username,
      'message': message,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
