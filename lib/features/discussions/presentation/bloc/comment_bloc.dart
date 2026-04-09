import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/discussion_repository.dart';
import 'comment_event.dart';
import 'comment_state.dart';

class CommentBloc extends Bloc<CommentEvent, CommentState> {
  final DiscussionRepository repository;
  StreamSubscription? _subscription;

  CommentBloc({required this.repository}) : super(CommentInitial()) {
    on<LoadComments>(_onLoadComments);
    on<RefreshCommentsRequested>((event, emit) => _onLoadComments(LoadComments(event.discussionId), emit));
    on<CommentsUpdated>(_onCommentsUpdated);
    on<AddCommentRequested>(_onAddComment);
  }

  Future<void> _onLoadComments(LoadComments event, Emitter<CommentState> emit) async {
    emit(CommentLoading());
    await _subscription?.cancel();
    _subscription = repository.getComments(event.discussionId).listen(
      (comments) => add(CommentsUpdated(comments)),
    );
  }

  void _onCommentsUpdated(CommentsUpdated event, Emitter<CommentState> emit) {
    emit(CommentLoaded(event.comments));
  }

  Future<void> _onAddComment(AddCommentRequested event, Emitter<CommentState> emit) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final comment = CommentEntity(
      id: '',
      userId: user.uid,
      username: user.displayName ?? 'Anonymous Reader',
      message: event.message,
      createdAt: DateTime.now(),
    );

    final result = await repository.addComment(event.discussionId, comment);
    result.fold(
      (failure) => emit(CommentError(failure.message)),
      (_) => null, // List will update via stream
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
