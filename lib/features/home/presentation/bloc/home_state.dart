import 'package:equatable/equatable.dart';
import '../../domain/entities/book_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<BookEntity> discoverBooks;
  final List<BookEntity> malayalamBooks;

  const HomeLoaded({
    required this.discoverBooks,
    required this.malayalamBooks,
  });

  @override
  List<Object?> get props => [discoverBooks, malayalamBooks];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
