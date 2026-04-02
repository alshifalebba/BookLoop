import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/book_usecases.dart';
import 'books_event.dart';
import 'books_state.dart';

class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final GetMalayalamBooksUseCase getMalayalamBooksUseCase;
  final SearchBooksUseCase searchBooksUseCase;
  final GetBookByIdUseCase getBookByIdUseCase;
  final GetApiBooksUseCase getApiBooksUseCase;
  final SearchApiBooksUseCase searchApiBooksUseCase;

  BooksBloc({
    required this.getMalayalamBooksUseCase,
    required this.searchBooksUseCase,
    required this.getBookByIdUseCase,
    required this.getApiBooksUseCase,
    required this.searchApiBooksUseCase,
  }) : super(const BooksState()) {
    on<FetchMalayalamBooksRequested>(_onFetchMalayalamBooksRequested);
    on<SearchBooksRequested>(_onSearchBooksRequested);
    on<FetchApiBooksRequested>(_onFetchApiBooksRequested);
    on<SearchApiBooksRequested>(_onSearchApiBooksRequested);
    on<FetchBookByIdRequested>(_onFetchBookByIdRequested);
    on<SelectBook>(_onSelectBook);
  }

  void _onSelectBook(SelectBook event, Emitter<BooksState> emit) {
    emit(BookDetailsLoaded(event.book));
  }

  Future<void> _onFetchMalayalamBooksRequested(
    FetchMalayalamBooksRequested event,
    Emitter<BooksState> emit,
  ) async {
    // We don't want to show a fullscreen loading state if API books are already loaded.
    // We can just trust the bloc to load it in the background or use a specific status.
    final result = await getMalayalamBooksUseCase();
    result.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (books) => emit(state.copyWith(
        malayalamBooks: books,
      )),
    );
  }

  Future<void> _onSearchBooksRequested(
    SearchBooksRequested event,
    Emitter<BooksState> emit,
  ) async {
    // Optional specific search not used in Phase B currently
  }

  Future<void> _onFetchApiBooksRequested(
    FetchApiBooksRequested event,
    Emitter<BooksState> emit,
  ) async {
    emit(state.copyWith(status: BooksStatus.loading));
    final result = await getApiBooksUseCase();
    result.fold(
      (failure) => emit(state.copyWith(
        status: BooksStatus.error,
        errorMessage: failure.message,
      )),
      (books) => emit(state.copyWith(
        status: BooksStatus.success,
        apiBooks: books,
      )),
    );
  }

  Future<void> _onSearchApiBooksRequested(
    SearchApiBooksRequested event,
    Emitter<BooksState> emit,
  ) async {
    emit(state.copyWith(status: BooksStatus.loading));
    if (event.query.isEmpty) {
      final result = await getApiBooksUseCase();
      result.fold(
        (failure) => emit(state.copyWith(
          status: BooksStatus.error,
          errorMessage: failure.message,
        )),
        (books) => emit(state.copyWith(
          status: BooksStatus.success,
          apiBooks: books,
        )),
      );
      return;
    }
    
    final result = await searchApiBooksUseCase(event.query);
    result.fold(
      (failure) => emit(state.copyWith(
        status: BooksStatus.error,
        errorMessage: failure.message,
      )),
      (books) => emit(state.copyWith(
        status: BooksStatus.success,
        apiBooks: books,
      )),
    );
  }

  Future<void> _onFetchBookByIdRequested(
    FetchBookByIdRequested event,
    Emitter<BooksState> emit,
  ) async {
    // 1. Check local cache first
    final cachedBook = [...state.apiBooks, ...state.malayalamBooks]
        .where((b) => b.id == event.id)
        .firstOrNull;

    if (cachedBook != null) {
      emit(BookDetailsLoaded(cachedBook));
      return;
    }

    // 2. If not in cache and looks like a Firestore book (optional: check source if possible)
    // For simplicity, we assume if it's not in our current API/Malayalam lists, 
    // it's a deep link to a Firestore book.
    emit(state.copyWith(status: BooksStatus.loading));
    
    try {
      final result = await getBookByIdUseCase(event.id);
      result.fold(
        (failure) {
          String userFriendlyMessage = 'Could not load book details.';
          if (failure.message.contains('unavailable')) {
            userFriendlyMessage = 'Book details are currently unavailable. Please check your connection or try again later.';
          } else if (failure.message.contains('not found')) {
            userFriendlyMessage = 'The book you are looking for does not exist or has been removed.';
          }
          emit(state.copyWith(
            status: BooksStatus.error,
            errorMessage: userFriendlyMessage,
          ));
        },
        (book) => emit(BookDetailsLoaded(book)),
      );
    } catch (e) {
      emit(state.copyWith(
        status: BooksStatus.error,
        errorMessage: 'An unexpected error occurred while loading book details.',
      ));
    }
  }
}
