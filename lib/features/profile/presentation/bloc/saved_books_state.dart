import 'package:equatable/equatable.dart';
import '../../domain/entities/saved_book_entity.dart';

abstract class SavedBooksState extends Equatable {
  const SavedBooksState();

  @override
  List<Object?> get props => [];
}

class SavedBooksInitial extends SavedBooksState {
  const SavedBooksInitial();
}

class SavedBooksLoading extends SavedBooksState {
  const SavedBooksLoading();
}

class SavedBooksLoaded extends SavedBooksState {
  final List<SavedBookEntity> books;
  final Set<String> savedBookIds;

  const SavedBooksLoaded({
    required this.books,
    required this.savedBookIds,
  });

  @override
  List<Object?> get props => [books, savedBookIds];
}

class SavedBooksError extends SavedBooksState {
  final String message;
  const SavedBooksError(this.message);

  @override
  List<Object?> get props => [message];
}
