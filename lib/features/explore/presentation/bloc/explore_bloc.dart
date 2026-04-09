import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/explore_repository.dart';
import 'explore_event.dart';
import 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final ExploreRepository repository;

  ExploreBloc({required this.repository}) : super(ExploreInitial()) {
    on<SearchBooksRequested>(_onSearch);
    on<CategoryFilterChanged>(_onCategoryChanged);
  }

  Future<void> _onSearch(SearchBooksRequested event, Emitter<ExploreState> emit) async {
    if (event.query.isEmpty) return;
    emit(ExploreLoading());
    final result = await repository.searchBooks(event.query);
    result.fold(
      (failure) => emit(ExploreError(failure.message)),
      (books) => emit(ExploreLoaded(books)),
    );
  }

  Future<void> _onCategoryChanged(CategoryFilterChanged event, Emitter<ExploreState> emit) async {
    emit(ExploreLoading());
    final result = await repository.getBooksByCategory(event.category);
    result.fold(
      (failure) => emit(ExploreError(failure.message)),
      (books) => emit(ExploreLoaded(books, currentCategory: event.category)),
    );
  }
}
