import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/review_entity.dart';
import '../repositories/reviews_repository.dart';

class GetReviewsUseCase {
  final ReviewsRepository repository;
  GetReviewsUseCase(this.repository);

  Stream<Either<Failure, List<ReviewEntity>>> call(String bookId) {
    return repository.getReviews(bookId);
  }
}

class AddReviewUseCase {
  final ReviewsRepository repository;
  AddReviewUseCase(this.repository);

  Future<Either<Failure, void>> call(String bookId, ReviewEntity review) async {
    return await repository.addReview(bookId, review);
  }
}

class GetUserReviewsUseCase {
  final ReviewsRepository repository;
  GetUserReviewsUseCase(this.repository);

  Future<Either<Failure, List<ReviewEntity>>> call(String userId) async {
    return await repository.getUserReviews(userId);
  }
}
