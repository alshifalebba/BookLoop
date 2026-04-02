import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/activity_entity.dart';
import '../entities/community_entity.dart';
import '../repositories/community_repository.dart';

class GetActivitiesUseCase {
  final CommunityRepository repository;
  GetActivitiesUseCase(this.repository);

  Future<Either<Failure, List<ActivityEntity>>> call() async {
    return await repository.getGlobalActivities();
  }
}

class LogActivityUseCase {
  final CommunityRepository repository;
  LogActivityUseCase(this.repository);

  Future<Either<Failure, void>> call(ActivityEntity activity) async {
    return await repository.logActivity(activity);
  }
}

class CreateCommunityUseCase {
  final CommunityRepository repository;
  CreateCommunityUseCase(this.repository);

  Future<Either<Failure, void>> call(CommunityEntity community) async {
    return await repository.createCommunity(community);
  }
}

class GetCommunitiesUseCase {
  final CommunityRepository repository;
  GetCommunitiesUseCase(this.repository);

  Future<Either<Failure, List<CommunityEntity>>> call() async {
    return await repository.getCommunities();
  }
}
