import '../../domain/entities/book_entity.dart';

class BookModel extends BookEntity {
  const BookModel({
    required super.id,
    required super.title,
    required super.author,
    required super.coverImage,
    required super.description,
    required super.genre,
    required super.averageRating,
    required super.reviewCount,
    super.publishedDate,
    super.language = 'Unknown',
    super.source = 'api',
    super.currentPage = 0,
    super.totalPages = 0,
  });

  factory BookModel.fromJson(Map<String, dynamic> json, String id) {
    return BookModel(
      id: id,
      title: json['title'] as String? ?? 'Unknown Title',
      author: json['author'] as String? ?? 'Unknown Author',
      coverImage: json['coverImage'] as String? ?? '',
      description: json['description'] as String? ?? '',
      genre: json['genre'] as String? ?? 'General',
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      publishedDate: json['publishedDate'] as String?,
      language: json['language'] as String? ?? 'Unknown',
      source: json['source'] as String? ?? 'firestore',
      currentPage: json['currentPage'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  factory BookModel.fromGoogleApi(Map<String, dynamic> item) {
    try {
      final volumeInfo = item['volumeInfo'] as Map<String, dynamic>? ?? {};
      final id = item['id'] as String? ?? '';

      final title = volumeInfo['title'] as String? ?? 'Unknown Title';

      final authorsList = volumeInfo['authors'];
      final String author;
      if (authorsList is List && authorsList.isNotEmpty) {
        author = authorsList.first.toString();
      } else {
        author = 'Unknown Author';
      }

      final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>?;
      String coverImage = '';
      if (imageLinks != null) {
        final raw = imageLinks['thumbnail'] as String? ??
            imageLinks['smallThumbnail'] as String? ??
            '';
        // Always use HTTPS — http:// images are blocked on Android by default
        coverImage = raw.replaceFirst('http://', 'https://');
      }

      final description =
          volumeInfo['description'] as String? ?? 'No description available.';

      final categoriesList = volumeInfo['categories'];
      final String genre;
      if (categoriesList is List && categoriesList.isNotEmpty) {
        genre = categoriesList.first.toString();
      } else {
        genre = 'General';
      }

      final publishedDate = volumeInfo['publishedDate'] as String?;
      final language = volumeInfo['language'] as String? ?? 'en';

      // Google Books does include averageRating and ratingsCount
      final averageRating =
          (volumeInfo['averageRating'] as num?)?.toDouble() ?? 0.0;
      final reviewCount = (volumeInfo['ratingsCount'] as num?)?.toInt() ?? 0;
      final pageCount = (volumeInfo['pageCount'] as num?)?.toInt() ?? 0;

      return BookModel(
        id: id,
        title: title,
        author: author,
        coverImage: coverImage,
        description: description,
        genre: genre,
        averageRating: averageRating,
        reviewCount: reviewCount,
        publishedDate: publishedDate,
        language: language,
        source: 'api',
        currentPage: 0,
        totalPages: pageCount,
      );
    } catch (e) {
      // Return a safe placeholder rather than crashing the whole list
      return BookModel(
        id: item['id'] as String? ?? 'unknown_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Unknown Title',
        author: 'Unknown Author',
        coverImage: '',
        description: '',
        genre: 'General',
        averageRating: 0.0,
        reviewCount: 0,
        source: 'api',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'coverImage': coverImage,
      'description': description,
      'genre': genre,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'publishedDate': publishedDate,
      'language': language,
      'source': source,
      'currentPage': currentPage,
      'totalPages': totalPages,
    };
  }

  factory BookModel.fromEntity(BookEntity entity) {
    return BookModel(
      id: entity.id,
      title: entity.title,
      author: entity.author,
      coverImage: entity.coverImage,
      description: entity.description,
      genre: entity.genre,
      averageRating: entity.averageRating,
      reviewCount: entity.reviewCount,
      publishedDate: entity.publishedDate,
      language: entity.language,
      source: entity.source,
      currentPage: entity.currentPage,
      totalPages: entity.totalPages,
    );
  }
}
