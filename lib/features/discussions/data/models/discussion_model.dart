import '../../domain/entities/discussion_entity.dart';

class DiscussionModel extends DiscussionEntity {
  const DiscussionModel({
    required super.id,
    required super.title,
    required super.description,
    super.category,
    required super.authorId,
    required super.authorName,
    super.authorPhotoUrl,
    required super.createdAt,
    super.likes,
  });

  factory DiscussionModel.fromJson(Map<String, dynamic> json, String id) {
    return DiscussionModel(
      id: id,
      title: json['title'] as String? ?? 'No Title',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Unknown',
      authorPhotoUrl: json['authorPhotoUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as dynamic).toDate()
          : DateTime.now(),
      likes: json['likes'] as int? ?? 0,
    );
  }

  factory DiscussionModel.fromEntity(DiscussionEntity entity) {
    return DiscussionModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      authorId: entity.authorId,
      authorName: entity.authorName,
      authorPhotoUrl: entity.authorPhotoUrl,
      createdAt: entity.createdAt,
      likes: entity.likes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'createdAt': createdAt,
      'likes': likes,
    };
  }
}
