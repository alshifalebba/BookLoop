import 'package:equatable/equatable.dart';

enum ActivityType { review, save, progress }

class ActivityEntity extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final ActivityType type;
  final String bookId;
  final String bookTitle;
  final String bookCover;
  final DateTime timestamp;
  final double? value; // rating or progress percentage

  const ActivityEntity({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.type,
    required this.bookId,
    required this.bookTitle,
    required this.bookCover,
    required this.timestamp,
    this.value,
  });

  @override
  List<Object?> get props => [
    id, userId, userName, userPhotoUrl, type, bookId, bookTitle, bookCover, timestamp, value,
  ];
}
