import 'package:flutter_bloc/flutter_bloc.dart';

/// Manage the current active tab index for the bottom navigation bar.
///
/// WHY a Cubit? It is a simple state manager perfectly suited for
/// keeping track of an integer (the tab index).
class NavCubit extends Cubit<int> {
  NavCubit() : super(0);

  /// Change the current index.
  void changeIndex(int index) => emit(index);
}
