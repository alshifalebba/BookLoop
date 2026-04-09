import 'package:equatable/equatable.dart';

abstract class DiscussionEvent extends Equatable {
  const DiscussionEvent();

  @override
  List<Object?> get props => [];
}

class GetDiscussionsRequested extends DiscussionEvent {}

class RefreshDiscussionsRequested extends DiscussionEvent {}

class CreateDiscussionRequested extends DiscussionEvent {
  final String title;
  final String description;
  final String category;

  const CreateDiscussionRequested({
    required this.title,
    required this.description,
    this.category = 'General',
  });

  @override
  List<Object?> get props => [title, description, category];
}

class DeleteDiscussionRequested extends DiscussionEvent {
  final String discussionId;

  const DeleteDiscussionRequested(this.discussionId);

  @override
  List<Object?> get props => [discussionId];
}
