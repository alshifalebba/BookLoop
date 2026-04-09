import 'package:equatable/equatable.dart';
import '../../domain/entities/saved_book_entity.dart';

abstract class SavedBooksEvent extends Equatable {
  const SavedBooksEvent();

  @override
  List<Object?> get props => [];
}

class FetchSavedBooksRequested extends SavedBooksEvent {
  const FetchSavedBooksRequested();
}

class ToggleSaveBookRequested extends SavedBooksEvent {
  final SavedBookEntity book;
  const ToggleSaveBookRequested(this.book);

  @override
  List<Object?> get props => [book];
}

class CheckBookSavedRequested extends SavedBooksEvent {
  final String bookId;
  const CheckBookSavedRequested(this.bookId);

  @override
  List<Object?> get props => [bookId];
}
