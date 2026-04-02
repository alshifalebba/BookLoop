import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/reviews_repository.dart';
import '../datasources/reviews_remote_data_source.dart';
import '../models/review_model.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  final ReviewsRemoteDataSource remoteDataSource;

  ReviewsRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<Either<Failure, List<ReviewEntity>>> getReviews(String bookId) {
    return remoteDataSource.getReviews(bookId).map(
      (reviews) => Right<Failure, List<ReviewEntity>>(reviews),
    ).handleError((e) {
      return Left<Failure, List<ReviewEntity>>(ServerFailure(e.toString()));
    });
  }

  @override
  Future<Either<Failure, void>> addReview(String bookId, ReviewEntity review) async {
    try {
      final model = ReviewModel.fromEntity(review);
      await remoteDataSource.addReview(bookId, model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ReviewEntity>>> getUserReviews(String userId) async {
    try {
      final reviews = await remoteDataSource.getUserReviews(userId);
      return Right(reviews.cast<ReviewEntity>());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
