import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../data/models/discussion_model.dart';
import '../../domain/repositories/discussion_repository.dart';
import 'discussion_event.dart';
import 'discussion_state.dart';

class DiscussionBloc extends Bloc<DiscussionEvent, DiscussionState> {
  final DiscussionRepository repository;
  final AuthRepository authRepository;

  DiscussionBloc({required this.repository, required this.authRepository}) : super(DiscussionInitial()) {
    on<GetDiscussionsRequested>(_onGetDiscussions);
    on<RefreshDiscussionsRequested>((event, emit) => _onGetDiscussions(GetDiscussionsRequested(), emit));
    on<CreateDiscussionRequested>(_onCreateDiscussion);
    on<DeleteDiscussionRequested>(_onDeleteDiscussion);
  }

  Future<void> _onGetDiscussions(
    GetDiscussionsRequested event,
    Emitter<DiscussionState> emit,
  ) async {
    emit(DiscussionLoading());
    final result = await repository.getDiscussions();
    result.fold(
      (failure) => emit(DiscussionError(failure.message)),
      (discussions) => emit(DiscussionLoaded(discussions)),
    );
  }

  Future<void> _onCreateDiscussion(
    CreateDiscussionRequested event,
    Emitter<DiscussionState> emit,
  ) async {
    emit(DiscussionLoading());

    // 1. Get current user data for attribution
    final userResult = await authRepository.getCurrentUser();

    await userResult.fold(
      (failure) async => emit(DiscussionError('Authentication failed: ${failure.message}')),
      (user) async {
        final discussion = DiscussionModel(
          id: '', // Firestore will generate ID
          title: event.title,
          description: event.description,
          category: event.category,
          authorId: user.uid,
          authorName: user.name,
          authorPhotoUrl: user.photoUrl,
          createdAt: DateTime.now(),
        );

        final result = await repository.createDiscussion(discussion);
        result.fold(
          (failure) => emit(DiscussionError(failure.message)),
          (_) => emit(DiscussionSuccess()),
        );
      },
    );
  }

  Future<void> _onDeleteDiscussion(
    DeleteDiscussionRequested event,
    Emitter<DiscussionState> emit,
  ) async {
    emit(DiscussionLoading());
    final result = await repository.deleteDiscussion(event.discussionId);
    result.fold(
      (failure) => emit(DiscussionError(failure.message)),
      (_) => emit(DiscussionDeleteSuccess()),
    );
  }
}
