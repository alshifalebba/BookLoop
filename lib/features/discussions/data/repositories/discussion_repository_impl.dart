import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../datasources/discussion_remote_datasource.dart';
import '../models/discussion_model.dart';
import '../models/comment_model.dart';
import '../../domain/entities/discussion_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/discussion_repository.dart';

class DiscussionRepositoryImpl implements DiscussionRepository {
  final DiscussionRemoteDataSource remoteDataSource;

  DiscussionRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<DiscussionEntity>>> getDiscussions() async {
    try {
      final models = await remoteDataSource.getDiscussions();
      return Right(models);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> createDiscussion(DiscussionEntity entity) async {
    try {
      final model = DiscussionModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        authorId: entity.authorId,
        authorName: entity.authorName,
        createdAt: entity.createdAt,
        category: entity.category,
        likes: entity.likes,
      );
      await remoteDataSource.createDiscussion(model);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Stream<List<CommentEntity>> getComments(String discussionId) {
    return remoteDataSource.getCommentsStream(discussionId);
  }

  @override
  Future<Either<Failure, void>> addComment(String discussionId, CommentEntity entity) async {
    try {
      final model = CommentModel(
        id: entity.id,
        userId: entity.userId,
        username: entity.username,
        message: entity.message,
        createdAt: entity.createdAt,
      );
      await remoteDataSource.addComment(discussionId, model);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDiscussion(String discussionId) async {
    try {
      await remoteDataSource.deleteDiscussion(discussionId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
