import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/review_entity.dart';

abstract class ReviewsRepository {
  Stream<Either<Failure, List<ReviewEntity>>> getReviews(String bookId);
  Future<Either<Failure, List<ReviewEntity>>> getUserReviews(String userId);
  Future<Either<Failure, void>> addReview(String bookId, ReviewEntity review);
}
