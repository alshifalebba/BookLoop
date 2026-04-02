import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';

abstract class ReviewsRemoteDataSource {
  Stream<List<ReviewModel>> getReviews(String bookId);
  Future<List<ReviewModel>> getUserReviews(String userId);
  Future<void> addReview(String bookId, ReviewModel review);
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  final FirebaseFirestore firestore;

  ReviewsRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<ReviewModel>> getReviews(String bookId) {
    return firestore
        .collection('books')
        .doc(bookId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList());
  }

  @override
  Future<List<ReviewModel>> getUserReviews(String userId) async {
    final snapshot = await firestore
        .collectionGroup('reviews')
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList();
  }

  @override
  Future<void> addReview(String bookId, ReviewModel review) async {
    final bookRef = firestore.collection('books').doc(bookId);
    final reviewRef = bookRef.collection('reviews').doc();

    await firestore.runTransaction((transaction) async {
      final bookDoc = await transaction.get(bookRef);

      if (!bookDoc.exists) {
        throw Exception("Book does not exist!");
      }

      final data = bookDoc.data()!;
      final double currentRating = (data['averageRating'] as num?)?.toDouble() ?? 0.0;
      final int currentReviewCount = (data['reviewCount'] as num?)?.toInt() ?? 0;

      final int newReviewCount = currentReviewCount + 1;
      final double newAverageRating =
          ((currentRating * currentReviewCount) + review.rating) / newReviewCount;

      transaction.set(reviewRef, review.toJson());
      transaction.update(bookRef, {
        'averageRating': newAverageRating,
        'reviewCount': newReviewCount,
      });
    });
  }
}
