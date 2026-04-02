import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/review_usecases.dart';
import '../../../community/domain/entities/activity_entity.dart';
import '../../../community/domain/usecases/community_usecases.dart';
import 'reviews_event.dart';
import 'reviews_state.dart';

class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  final GetReviewsUseCase getReviewsUseCase;
  final AddReviewUseCase addReviewUseCase;
  final LogActivityUseCase logActivityUseCase;

  ReviewsBloc({
    required this.getReviewsUseCase,
    required this.addReviewUseCase,
    required this.logActivityUseCase,
  }) : super(ReviewsInitial()) {
    on<FetchReviewsRequested>(_onFetchReviewsRequested);
    on<AddReviewRequested>(_onAddReviewRequested);
  }

  Future<void> _onFetchReviewsRequested(
    FetchReviewsRequested event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    await emit.forEach(
      getReviewsUseCase(event.bookId),
      onData: (result) => result.fold(
        (failure) => ReviewsError(failure.message),
        (reviews) => ReviewsLoaded(reviews),
      ),
      onError: (error, stackTrace) => ReviewsError(error.toString()),
    );
  }

  Future<void> _onAddReviewRequested(
    AddReviewRequested event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewSubmissionInProgress());
    final result = await addReviewUseCase(event.bookId, event.review);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (_) {
        // Log social activity
        logActivityUseCase(ActivityEntity(
          id: '',
          userId: event.review.userId,
          userName: event.review.userName,
          userPhotoUrl: event.review.userImage,
          type: ActivityType.review,
          bookId: event.bookId,
          bookTitle: event.bookTitle,
          bookCover: event.bookCover,
          timestamp: DateTime.now(),
          value: event.review.rating,
        ));
        emit(ReviewSubmissionSuccess());
      },
    );
  }
}
