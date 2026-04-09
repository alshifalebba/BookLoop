import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repositories/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository repository;

  List<BookEntity> _discoverBooks = [];
  List<BookEntity> _malayalamBooks = [];

  HomeBloc({required this.repository}) : super(HomeInitial()) {
    on<LoadDiscoverBooks>(_onLoadHome);
    on<RefreshHome>((event, emit) => _onLoadHome(const LoadDiscoverBooks(), emit));
  }

  Future<void> _onLoadHome(
    LoadDiscoverBooks event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());

    // Fetch both sections in parallel for a refined experience
    final results = await Future.wait([
      repository.getDiscoverBooks(event.query),
      repository.getMalayalamPicks(),
    ]);

    final discoverResult = results[0];
    final malayalamResult = results[1];

    discoverResult.fold(
      (failure) => emit(HomeError(failure.message)),
      (books) {
        _discoverBooks = books;
        malayalamResult.fold(
          (failure) => emit(HomeError(failure.message)),
          (mBooks) {
            _malayalamBooks = mBooks;
            emit(HomeLoaded(
              discoverBooks: _discoverBooks,
              malayalamBooks: _malayalamBooks,
            ));
          },
        );
      },
    );
  }
}
