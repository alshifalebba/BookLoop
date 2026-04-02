import 'package:equatable/equatable.dart';
import '../../domain/entities/community_entity.dart';

abstract class CommunityEvent extends Equatable {
  const CommunityEvent();

  @override
  List<Object?> get props => [];
}

class FetchActivitiesRequested extends CommunityEvent {}

class FetchCommunitiesRequested extends CommunityEvent {}

class CreateCommunityRequested extends CommunityEvent {
  final CommunityEntity community;
  const CreateCommunityRequested(this.community);

  @override
  List<Object?> get props => [community];
}
