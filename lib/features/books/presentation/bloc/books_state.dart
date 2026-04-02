import 'package:equatable/equatable.dart';
import '../../domain/entities/book_entity.dart';

enum BooksStatus { initial, loading, success, error }

class BooksState extends Equatable {
  final BooksStatus status;
  final List<BookEntity> apiBooks;
  final List<BookEntity> malayalamBooks;
  final BookEntity? selectedBook;
  final String errorMessage;

  const BooksState({
    this.status = BooksStatus.initial,
    this.apiBooks = const [],
    this.malayalamBooks = const [],
    this.selectedBook,
    this.errorMessage = '',
  });

  BooksState copyWith({
    BooksStatus? status,
    List<BookEntity>? apiBooks,
    List<BookEntity>? malayalamBooks,
    BookEntity? selectedBook,
    String? errorMessage,
  }) {
    return BooksState(
      status: status ?? this.status,
      apiBooks: apiBooks ?? this.apiBooks,
      malayalamBooks: malayalamBooks ?? this.malayalamBooks,
      selectedBook: selectedBook ?? this.selectedBook,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        apiBooks,
        malayalamBooks,
        selectedBook,
        errorMessage,
      ];
}

// Backward compatibility or specific subclasses if needed
class BookDetailsLoaded extends BooksState {
  const BookDetailsLoaded(BookEntity book) : super(status: BooksStatus.success, selectedBook: book);
}

class BooksError extends BooksState {
  const BooksError(String message) : super(status: BooksStatus.error, errorMessage: message);
}
