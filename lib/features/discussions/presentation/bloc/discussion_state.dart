import 'package:equatable/equatable.dart';
import '../../domain/entities/discussion_entity.dart';

abstract class DiscussionState extends Equatable {
  const DiscussionState();

  @override
  List<Object?> get props => [];
}

class DiscussionInitial extends DiscussionState {}

class DiscussionLoading extends DiscussionState {}

class DiscussionLoaded extends DiscussionState {
  final List<DiscussionEntity> discussions;
  const DiscussionLoaded(this.discussions);

  @override
  List<Object?> get props => [discussions];
}

/// Emitted after a new discussion is successfully posted.
class DiscussionSuccess extends DiscussionState {}

class DiscussionDeleteSuccess extends DiscussionState {}

class DiscussionError extends DiscussionState {
  final String message;
  const DiscussionError(this.message);

  @override
  List<Object?> get props => [message];
}
