import 'package:equatable/equatable.dart';
import '../../domain/entities/comment_entity.dart';

abstract class CommentEvent extends Equatable {
  const CommentEvent();
  @override
  List<Object?> get props => [];
}

class LoadComments extends CommentEvent {
  final String discussionId;
  const LoadComments(this.discussionId);
  @override
  List<Object?> get props => [discussionId];
}

class CommentsUpdated extends CommentEvent {
  final List<CommentEntity> comments;
  const CommentsUpdated(this.comments);
  @override
  List<Object?> get props => [comments];
}

class AddCommentRequested extends CommentEvent {
  final String discussionId;
  final String message;
  const AddCommentRequested({required this.discussionId, required this.message});
  @override
  List<Object?> get props => [discussionId, message];
}

class RefreshCommentsRequested extends CommentEvent {
  final String discussionId;
  const RefreshCommentsRequested(this.discussionId);
  @override
  List<Object?> get props => [discussionId];
}
