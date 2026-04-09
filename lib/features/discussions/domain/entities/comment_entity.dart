import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String userId;
  final String username;
  final String message;
  final DateTime createdAt;

  const CommentEntity({
    required this.id,
    required this.userId,
    required this.username,
    required this.message,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, username, message, createdAt];
}
