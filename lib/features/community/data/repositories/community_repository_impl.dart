import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../datasources/community_remote_data_source.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/community_entity.dart';
import '../../domain/repositories/community_repository.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  final CommunityRemoteDataSource remoteDataSource;

  CommunityRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ActivityEntity>>> getGlobalActivities() async {
    try {
      final activities = await remoteDataSource.getGlobalActivities();
      return Right(activities);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logActivity(ActivityEntity activity) async {
    try {
      await remoteDataSource.logActivity(activity);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createCommunity(CommunityEntity community) async {
    try {
      await remoteDataSource.createCommunity(community);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CommunityEntity>>> getCommunities() async {
    try {
      final communities = await remoteDataSource.getCommunities();
      return Right(communities);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
