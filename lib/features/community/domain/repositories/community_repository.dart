import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/activity_entity.dart';
import '../entities/community_entity.dart';

abstract class CommunityRepository {
  Future<Either<Failure, List<ActivityEntity>>> getGlobalActivities();
  Future<Either<Failure, void>> logActivity(ActivityEntity activity);
  Future<Either<Failure, void>> createCommunity(CommunityEntity community);
  Future<Either<Failure, List<CommunityEntity>>> getCommunities();
}
