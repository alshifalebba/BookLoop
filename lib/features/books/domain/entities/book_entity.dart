import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String title;
  final String author;
  final String coverImage;
  final String description;
  final String genre;
  final double averageRating;
  final int reviewCount;
  final String? publishedDate;
  final String language;
  final String source;
  final int currentPage;
  final int totalPages;

  const BookEntity({
    required this.id,
    required this.title,
    required this.author,
    required this.coverImage,
    required this.description,
    required this.genre,
    required this.averageRating,
    required this.reviewCount,
    this.publishedDate,
    this.language = 'Unknown',
    this.source = 'api',
    this.currentPage = 0,
    this.totalPages = 0,
  });

  BookEntity copyWith({
    String? id,
    String? title,
    String? author,
    String? coverImage,
    String? description,
    String? genre,
    double? averageRating,
    int? reviewCount,
    String? publishedDate,
    String? language,
    String? source,
    int? currentPage,
    int? totalPages,
  }) {
    return BookEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverImage: coverImage ?? this.coverImage,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      publishedDate: publishedDate ?? this.publishedDate,
      language: language ?? this.language,
      source: source ?? this.source,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        author,
        coverImage,
        description,
        genre,
        averageRating,
        reviewCount,
        publishedDate,
        language,
        source,
        currentPage,
        totalPages,
      ];
}
