import 'package:equatable/equatable.dart';

abstract class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

class SearchBooksRequested extends ExploreEvent {
  final String query;
  const SearchBooksRequested(this.query);

  @override
  List<Object?> get props => [query];
}

class CategoryFilterChanged extends ExploreEvent {
  final String category;
  const CategoryFilterChanged(this.category);

  @override
  List<Object?> get props => [category];
}
