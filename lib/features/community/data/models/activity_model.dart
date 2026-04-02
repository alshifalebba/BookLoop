import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/activity_entity.dart';

class ActivityModel extends ActivityEntity {
  const ActivityModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.userPhotoUrl,
    required super.type,
    required super.bookId,
    required super.bookTitle,
    required super.bookCover,
    required super.timestamp,
    super.value,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json, String id) {
    return ActivityModel(
      id: id,
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'A Reader',
      userPhotoUrl: json['userPhotoUrl'] as String?,
      type: ActivityType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'save'),
        orElse: () => ActivityType.save,
      ),
      bookId: json['bookId'] as String? ?? '',
      bookTitle: json['bookTitle'] as String? ?? 'A Book',
      bookCover: json['bookCover'] as String? ?? '',
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      value: (json['value'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'type': type.name,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookCover': bookCover,
      'timestamp': Timestamp.fromDate(timestamp),
      'value': value,
    };
  }

  factory ActivityModel.fromEntity(ActivityEntity entity) {
    return ActivityModel(
      id: entity.id,
      userId: entity.userId,
      userName: entity.userName,
      userPhotoUrl: entity.userPhotoUrl,
      type: entity.type,
      bookId: entity.bookId,
      bookTitle: entity.bookTitle,
      bookCover: entity.bookCover,
      timestamp: entity.timestamp,
      value: entity.value,
    );
  }
}
