import 'package:equatable/equatable.dart';
import '../../domain/entities/book_entity.dart';

abstract class BooksEvent extends Equatable {
  const BooksEvent();

  @override
  List<Object?> get props => [];
}

class FetchMalayalamBooksRequested extends BooksEvent {}
class SearchBooksRequested extends BooksEvent {
  final String query;
  const SearchBooksRequested(this.query);
  @override
  List<Object?> get props => [query];
}

class FetchApiBooksRequested extends BooksEvent {}
class SearchApiBooksRequested extends BooksEvent {
  final String query;
  const SearchApiBooksRequested(this.query);
  @override
  List<Object?> get props => [query];
}

class FetchBookByIdRequested extends BooksEvent {
  final String id;
  const FetchBookByIdRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class SelectBook extends BooksEvent {
  final BookEntity book;
  const SelectBook(this.book);
  @override
  List<Object?> get props => [book];
}
