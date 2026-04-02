import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/activity_model.dart';
import '../models/community_model.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/community_entity.dart';

abstract class CommunityRemoteDataSource {
  Future<List<ActivityModel>> getGlobalActivities();
  Future<void> logActivity(ActivityEntity activity);
  Future<void> createCommunity(CommunityEntity community);
  Future<List<CommunityModel>> getCommunities();
}

class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  final FirebaseFirestore firestore;

  CommunityRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<ActivityModel>> getGlobalActivities() async {
    final snapshot = await firestore
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => ActivityModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> logActivity(ActivityEntity activity) async {
    final activityModel = ActivityModel.fromEntity(activity);
    await firestore.collection('activities').add(activityModel.toJson());
  }

  @override
  Future<void> createCommunity(CommunityEntity community) async {
    final communityModel = CommunityModel.fromEntity(community);
    await firestore.collection('communities').add(communityModel.toJson());
  }

  @override
  Future<List<CommunityModel>> getCommunities() async {
    final snapshot = await firestore
        .collection('communities')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => CommunityModel.fromJson(doc.data(), doc.id))
        .toList();
  }
}
