import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/profile_usecases.dart';
import '../../domain/usecases/update_reading_progress.dart';
import '../../../community/domain/entities/activity_entity.dart';
import '../../../community/domain/usecases/community_usecases.dart';
import '../../../reviews/domain/usecases/review_usecases.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetSavedBooksUseCase getSavedBooksUseCase;
  final SaveBookUseCase saveBookUseCase;
  final UnsaveBookUseCase unsaveBookUseCase;
  final GetUserReviewsUseCase getUserReviewsUseCase;
  final UpdateReadingProgressUseCase updateReadingProgressUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final UploadProfileImageUseCase uploadProfileImageUseCase;
  final LogActivityUseCase logActivityUseCase;

  ProfileBloc({
    required this.getSavedBooksUseCase,
    required this.saveBookUseCase,
    required this.unsaveBookUseCase,
    required this.getUserReviewsUseCase,
    required this.updateReadingProgressUseCase,
    required this.updateProfileUseCase,
    required this.uploadProfileImageUseCase,
    required this.logActivityUseCase,
  }) : super(const ProfileState()) {
    on<FetchSavedBooksRequested>(_onFetchSavedBooksRequested);
    on<FetchProfileDataRequested>(_onFetchProfileDataRequested);
    on<SaveBookRequested>(_onSaveBookRequested);
    on<UnsaveBookRequested>(_onUnsaveBookRequested);
    on<UpdateReadingProgressRequested>(_onUpdateReadingProgressRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
    on<UpdateProfileImageRequested>(_onUpdateProfileImageRequested);
  }

  Future<void> _onFetchProfileDataRequested(
    FetchProfileDataRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    
    final savedBooksResult = await getSavedBooksUseCase(event.userId);
    final reviewsResult = await getUserReviewsUseCase(event.userId);

    savedBooksResult.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (books) {
        reviewsResult.fold(
          (failure) => emit(state.copyWith(
            status: ProfileStatus.success, // Still success as books loaded
            savedBooks: books,
            errorMessage: 'Could not load reviews count',
          )),
          (reviews) => emit(state.copyWith(
            status: ProfileStatus.success,
            savedBooks: books,
            reviewsCount: reviews.length,
          )),
        );
      },
    );
  }

  Future<void> _onFetchSavedBooksRequested(
    FetchSavedBooksRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await getSavedBooksUseCase(event.userId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (books) => emit(state.copyWith(
        status: ProfileStatus.success,
        savedBooks: books,
      )),
    );
  }

  Future<void> _onSaveBookRequested(
    SaveBookRequested event,
    Emitter<ProfileState> emit,
  ) async {
    // Optimistic UI update
    final currentBooks = List.of(state.savedBooks);
    final optimisticBooks = [...currentBooks, event.book];
    emit(state.copyWith(savedBooks: optimisticBooks));

    final result = await saveBookUseCase(event.userId, event.book);
    result.fold(
      (failure) {
        // Rollback on failure
        emit(state.copyWith(
          savedBooks: currentBooks,
          status: ProfileStatus.error,
          errorMessage: failure.message,
        ));
      },
      (_) {
        // Log social activity for saving a book
        logActivityUseCase(ActivityEntity(
          id: '',
          userId: event.userId,
          userName: 'A Reader',
          type: ActivityType.save,
          bookId: event.book.id,
          bookTitle: event.book.title,
          bookCover: event.book.coverImage,
          timestamp: DateTime.now(),
        ));
      },
    );
  }

  Future<void> _onUnsaveBookRequested(
    UnsaveBookRequested event,
    Emitter<ProfileState> emit,
  ) async {
    // Optimistic UI update
    final currentBooks = List.of(state.savedBooks);
    final optimisticBooks = currentBooks.where((b) => b.id != event.bookId).toList();
    emit(state.copyWith(savedBooks: optimisticBooks));

    final result = await unsaveBookUseCase(event.userId, event.bookId);
    result.fold(
      (failure) {
        // Rollback on failure
        emit(state.copyWith(
          savedBooks: currentBooks,
          status: ProfileStatus.error,
          errorMessage: failure.message,
        ));
      },
      (_) {}, // Keep optimistic update
    );
  }

  Future<void> _onUpdateReadingProgressRequested(
    UpdateReadingProgressRequested event,
    Emitter<ProfileState> emit,
  ) async {
    // Optimistic UI update
    final currentBooks = List.of(state.savedBooks);
    final updatedBooks = currentBooks.map((b) {
      if (b.id == event.bookId) {
        return b.copyWith(
          currentPage: event.currentPage,
          totalPages: event.totalPages,
        );
      }
      return b;
    }).toList();
    
    emit(state.copyWith(savedBooks: updatedBooks));

    final result = await updateReadingProgressUseCase(UpdateReadingProgressParams(
      userId: event.userId,
      bookId: event.bookId,
      currentPage: event.currentPage,
      totalPages: event.totalPages,
    ));

    result.fold(
      (failure) {
        // Rollback on failure
        emit(state.copyWith(
          savedBooks: currentBooks,
          status: ProfileStatus.error,
          errorMessage: 'Failed to sync progress: ${failure.message}',
        ));
      },
      (_) {
        // Log social activity for significant progress (e.g. every update)
        final book = updatedBooks.firstWhere((b) => b.id == event.bookId);
        logActivityUseCase(ActivityEntity(
          id: '',
          userId: event.userId,
          userName: 'A Reader',
          type: ActivityType.progress,
          bookId: event.bookId,
          bookTitle: book.title,
          bookCover: book.coverImage,
          timestamp: DateTime.now(),
          value: (event.currentPage / event.totalPages) * 100,
        ));
      },
    );
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    
    final result = await updateProfileUseCase(
      userId: event.userId,
      name: event.name,
      bio: event.bio,
      photoUrl: event.photoUrl,
    );
    
    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(status: ProfileStatus.success)),
    );
  }

  Future<void> _onUpdateProfileImageRequested(
    UpdateProfileImageRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    
    // 1. Upload image
    final uploadResult = await uploadProfileImageUseCase(event.userId, event.imageFile);
    
    await uploadResult.fold(
      (failure) async => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (imageUrl) async {
        // 2. Update profile with new image URL
        final updateResult = await updateProfileUseCase(
          userId: event.userId,
          photoUrl: imageUrl,
        );
        
        updateResult.fold(
          (failure) => emit(state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.message,
          )),
          (_) => emit(state.copyWith(status: ProfileStatus.success)),
        );
      },
    );
  }
}
