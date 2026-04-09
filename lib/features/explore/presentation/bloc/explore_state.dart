import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/book_entity.dart';

abstract class ExploreState extends Equatable {
  const ExploreState();

  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<BookEntity> books;
  final String currentCategory;

  const ExploreLoaded(this.books, {this.currentCategory = 'All'});

  @override
  List<Object?> get props => [books, currentCategory];
}

class ExploreError extends ExploreState {
  final String message;
  const ExploreError(this.message);

  @override
  List<Object?> get props => [message];
}
