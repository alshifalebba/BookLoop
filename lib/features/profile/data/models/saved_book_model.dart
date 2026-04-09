import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/saved_book_entity.dart';

class SavedBookModel extends SavedBookEntity {
  const SavedBookModel({
    required super.id,
    required super.title,
    required super.author,
    super.coverImage,
    required super.rating,
    required super.source,
    required super.savedAt,
  });

  factory SavedBookModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SavedBookModel(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      coverImage: data['coverImage'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      source: data['source'] ?? 'custom',
      savedAt: (data['savedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'author': author,
      'coverImage': coverImage,
      'rating': rating,
      'source': source,
      'savedAt': Timestamp.fromDate(savedAt),
    };
  }
}
