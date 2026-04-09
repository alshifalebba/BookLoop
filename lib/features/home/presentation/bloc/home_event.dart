import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched to load the discovery section on the home page.
class LoadDiscoverBooks extends HomeEvent {
  final String query;

  const LoadDiscoverBooks({this.query = 'fiction'});

  @override
  List<Object?> get props => [query];
}

/// Dispatched to load Malayalam-specific picks.
class LoadMalayalamPicks extends HomeEvent {}

class RefreshHome extends HomeEvent {}
