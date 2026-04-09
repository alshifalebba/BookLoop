import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/saved_books_repository.dart';
import 'saved_books_event.dart';
import 'saved_books_state.dart';

class SavedBooksBloc extends Bloc<SavedBooksEvent, SavedBooksState> {
  final SavedBooksRepository repository;

  SavedBooksBloc({required this.repository}) : super(const SavedBooksInitial()) {
    on<FetchSavedBooksRequested>(_onFetchSavedBooks);
    on<ToggleSaveBookRequested>(_onToggleSaveBook);
    on<CheckBookSavedRequested>(_onCheckBookSaved);
  }

  Future<void> _onFetchSavedBooks(
    FetchSavedBooksRequested event,
    Emitter<SavedBooksState> emit,
  ) async {
    emit(const SavedBooksLoading());

    final result = await repository.getSavedBooks();

    result.fold(
      (failure) => emit(SavedBooksError(failure.message)),
      (books) => emit(SavedBooksLoaded(
        books: books,
        savedBookIds: books.map((b) => b.id).toSet(),
      )),
    );
  }

  Future<void> _onToggleSaveBook(
    ToggleSaveBookRequested event,
    Emitter<SavedBooksState> emit,
  ) async {
    final currentState = state;
    if (currentState is SavedBooksLoaded) {
      final bool isCurrentlySaved = currentState.savedBookIds.contains(event.book.id);

      if (isCurrentlySaved) {
        // Unsave
        final result = await repository.unsaveBook(event.book.id);
        result.fold(
          (failure) => emit(SavedBooksError(failure.message)),
          (_) {
            final newBooks = currentState.books.where((b) => b.id != event.book.id).toList();
            final newIds = currentState.savedBookIds.where((id) => id != event.book.id).toSet();
            emit(SavedBooksLoaded(books: newBooks, savedBookIds: newIds));
          },
        );
      } else {
        // Save
        final result = await repository.saveBook(event.book);
        result.fold(
          (failure) => emit(SavedBooksError(failure.message)),
          (_) {
            final newBooks = [event.book, ...currentState.books];
            final newIds = {...currentState.savedBookIds, event.book.id};
            emit(SavedBooksLoaded(books: newBooks, savedBookIds: newIds));
          },
        );
      }
    } else {
      // If not loaded, just perform action and refresh
      if (await _isBookSaved(event.book.id)) {
        await repository.unsaveBook(event.book.id);
      } else {
        await repository.saveBook(event.book);
      }
      add(const FetchSavedBooksRequested());
    }
  }

  Future<void> _onCheckBookSaved(
    CheckBookSavedRequested event,
    Emitter<SavedBooksState> emit,
  ) async {
    // This is primarily handled by the Loaded state's ID set, 
    // but if we need a one-off check, we could implement it here.
    // For now, we rely on the Fetch event being called at app start or profile load.
  }

  Future<bool> _isBookSaved(String bookId) async {
    final result = await repository.isBookSaved(bookId);
    return result.getOrElse(() => false);
  }
}
