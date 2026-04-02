import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/community_usecases.dart';
import 'community_event.dart';
import 'community_state.dart';

class CommunityBloc extends Bloc<CommunityEvent, CommunityState> {
  final GetActivitiesUseCase getActivitiesUseCase;
  final GetCommunitiesUseCase getCommunitiesUseCase;
  final CreateCommunityUseCase createCommunityUseCase;

  CommunityBloc({
    required this.getActivitiesUseCase,
    required this.getCommunitiesUseCase,
    required this.createCommunityUseCase,
  }) : super(const CommunityState()) {
    on<FetchActivitiesRequested>(_onFetchActivitiesRequested);
    on<FetchCommunitiesRequested>(_onFetchCommunitiesRequested);
    on<CreateCommunityRequested>(_onCreateCommunityRequested);
  }

  Future<void> _onFetchActivitiesRequested(
    FetchActivitiesRequested event,
    Emitter<CommunityState> emit,
  ) async {
    emit(state.copyWith(status: CommunityStatus.loading));
    final result = await getActivitiesUseCase();
    result.fold(
      (failure) => emit(state.copyWith(
        status: CommunityStatus.error,
        errorMessage: failure.message,
      )),
      (activities) => emit(state.copyWith(
        status: CommunityStatus.success,
        activities: activities,
      )),
    );
  }

  Future<void> _onFetchCommunitiesRequested(
    FetchCommunitiesRequested event,
    Emitter<CommunityState> emit,
  ) async {
    emit(state.copyWith(status: CommunityStatus.loading));
    final result = await getCommunitiesUseCase();
    result.fold(
      (failure) => emit(state.copyWith(
        status: CommunityStatus.error,
        errorMessage: failure.message,
      )),
      (communities) => emit(state.copyWith(
        status: CommunityStatus.success,
        communities: communities,
      )),
    );
  }

  Future<void> _onCreateCommunityRequested(
    CreateCommunityRequested event,
    Emitter<CommunityState> emit,
  ) async {
    emit(state.copyWith(status: CommunityStatus.loading));
    final result = await createCommunityUseCase(event.community);
    result.fold(
      (failure) => emit(state.copyWith(
        status: CommunityStatus.error,
        errorMessage: failure.message,
      )),
      (_) {
        emit(state.copyWith(status: CommunityStatus.success));
        add(FetchCommunitiesRequested()); // Refresh list immediately
      },
    );
  }
}
