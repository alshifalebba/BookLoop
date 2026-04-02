import 'package:equatable/equatable.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/community_entity.dart';

enum CommunityStatus { initial, loading, success, error }

class CommunityState extends Equatable {
  final CommunityStatus status;
  final List<ActivityEntity> activities;
  final List<CommunityEntity> communities;
  final String? errorMessage;

  const CommunityState({
    this.status = CommunityStatus.initial,
    this.activities = const [],
    this.communities = const [],
    this.errorMessage,
  });

  CommunityState copyWith({
    CommunityStatus? status,
    List<ActivityEntity>? activities,
    List<CommunityEntity>? communities,
    String? errorMessage,
  }) {
    return CommunityState(
      status: status ?? this.status,
      activities: activities ?? this.activities,
      communities: communities ?? this.communities,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, activities, communities, errorMessage];
}
