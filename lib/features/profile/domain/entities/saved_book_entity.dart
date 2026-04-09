import 'package:equatable/equatable.dart';

class SavedBookEntity extends Equatable {
  final String id;
  final String title;
  final String author;
  final String? coverImage;
  final double rating;
  final String source;
  final DateTime savedAt;

  const SavedBookEntity({
    required this.id,
    required this.title,
    required this.author,
    this.coverImage,
    required this.rating,
    required this.source,
    required this.savedAt,
  });

  @override
  List<Object?> get props => [id, title, author, coverImage, rating, source, savedAt];
}
