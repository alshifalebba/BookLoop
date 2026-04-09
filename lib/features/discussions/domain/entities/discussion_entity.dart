import 'package:equatable/equatable.dart';

class DiscussionEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String? category; // New field for Genre/Category
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;
  final DateTime createdAt;
  final int likes;

  const DiscussionEntity({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'General',
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl,
    required this.createdAt,
    this.likes = 0,
  });

  @override
  List<Object?> get props => [id, title, description, category, authorId, authorName, authorPhotoUrl, createdAt, likes];
}
