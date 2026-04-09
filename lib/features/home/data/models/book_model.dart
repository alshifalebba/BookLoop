import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/book_entity.dart';

class BookModel extends BookEntity {
  const BookModel({
    required super.id,
    required super.title,
    required super.authors,
    required super.description,
    super.thumbnailUrl,
    super.previewLink,
    super.category,
    super.rating,
    super.pageCount,
    super.language,
    super.source = 'api',
    super.publisher,
    super.publishedYear,
    super.thoughts,
    super.createdAt,
  });

  /// Safely parse JSON from Google Books API.
  factory BookModel.fromJson(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] as Map<String, dynamic>? ?? {};

    return BookModel(
      id: json['id'] as String? ?? 'no-id',
      title: volumeInfo['title'] as String? ?? 'No Title',
      authors: (volumeInfo['authors'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['Unknown Author'],
      description: volumeInfo['description'] as String? ?? 'No description available.',
      thumbnailUrl: volumeInfo['imageLinks']?['thumbnail']?.toString().replaceFirst('http:', 'https:'),
      previewLink: volumeInfo['previewLink']?.toString(),
      category: (volumeInfo['categories'] as List<dynamic>?)?.first?.toString(),
      rating: (volumeInfo['averageRating'] as num?)?.toDouble(),
      pageCount: volumeInfo['pageCount'] as int?,
      source: 'api',
      createdAt: DateTime.now(),
    );
  }

  /// Parse from Firestore document data (Specifically for Malayalam Books).
  factory BookModel.fromFirestore(Map<String, dynamic> json, String docId) {
    DateTime? parsedDate;
    if (json['createdAt'] != null) {
      if (json['createdAt'] is Timestamp) {
        parsedDate = (json['createdAt'] as Timestamp).toDate();
      } else if (json['createdAt'] is String) {
        parsedDate = DateTime.tryParse(json['createdAt'] as String);
      }
    }

    return BookModel(
      id: docId,
      title: json['title'] as String? ?? 'No Title',
      authors: (json['authors'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['Unknown Author'],
      description: json['description'] as String? ?? 'No description available.',
      thumbnailUrl: json['coverImage'] as String? ?? json['thumbnailUrl'] as String?,
      previewLink: json['previewLink'] as String?,
      category: json['category'] as String? ?? json['genre'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      pageCount: json['pageCount'] as int?,
      language: json['language'] as String? ?? 'Malayalam',
      publisher: json['publisher'] as String?,
      publishedYear: json['publishedYear']?.toString(),
      thoughts: json['thoughts'] as String?,
      source: 'firestore',
      createdAt: parsedDate ?? DateTime.now(),
    );
  }

  /// Convert model back to Firestore format for seeding/syncing.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'authors': authors,
      'description': description,
      'coverImage': thumbnailUrl,
      'previewLink': previewLink,
      'category': category,
      'rating': rating,
      'pageCount': pageCount,
      'language': language ?? 'Malayalam',
      'publisher': publisher,
      'publishedYear': publishedYear,
      'thoughts': thoughts,
      'source': 'firestore',
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  // Preserve original toJson for any API-specific needs if legacy code uses it.
  Map<String, dynamic> toJson() => toFirestore();
}
