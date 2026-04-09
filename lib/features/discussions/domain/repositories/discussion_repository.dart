import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/discussion_entity.dart';
import '../entities/comment_entity.dart';

abstract class DiscussionRepository {
  Future<Either<Failure, List<DiscussionEntity>>> getDiscussions();
  Future<Either<Failure, void>> createDiscussion(DiscussionEntity discussion);
  
  // New: Real-time comments
  Stream<List<CommentEntity>> getComments(String discussionId);
  Future<Either<Failure, void>> addComment(String discussionId, CommentEntity comment);
  Future<Either<Failure, void>> deleteDiscussion(String discussionId);
}
