import 'package:equatable/equatable.dart';

/// Pure data class representing a book in the app.
class BookEntity extends Equatable {
  final String id;
  final String title;
  final List<String> authors;
  final String description;
  final String? thumbnailUrl;
  final String? previewLink;
  final String? category;
  final double? rating;
  final int? pageCount;
  final String? language;
  final String source; // 'api' or 'firestore'
  
  // New: Malayalam specific metadata
  final String? publisher;
  final String? publishedYear;
  final String? thoughts;
  final DateTime? createdAt;

  const BookEntity({
    required this.id,
    required this.title,
    required this.authors,
    required this.description,
    this.thumbnailUrl,
    this.previewLink,
    this.category,
    this.rating,
    this.pageCount,
    this.language,
    this.source = 'api',
    this.publisher,
    this.publishedYear,
    this.thoughts,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        authors,
        description,
        thumbnailUrl,
        previewLink,
        category,
        rating,
        pageCount,
        source,
        publisher,
        publishedYear,
        thoughts,
        createdAt,
      ];
}
