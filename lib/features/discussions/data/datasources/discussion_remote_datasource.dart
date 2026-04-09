import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/discussion_model.dart';
import '../models/comment_model.dart';

abstract class DiscussionRemoteDataSource {
  Future<List<DiscussionModel>> getDiscussions();
  Future<void> createDiscussion(DiscussionModel discussion);
  
  // New: Comment stream and addition
  Stream<List<CommentModel>> getCommentsStream(String discussionId);
  Future<void> addComment(String discussionId, CommentModel comment);
  Future<void> deleteDiscussion(String discussionId);
}

class DiscussionRemoteDataSourceImpl implements DiscussionRemoteDataSource {
  final FirebaseFirestore firestore;

  DiscussionRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<DiscussionModel>> getDiscussions() async {
    try {
      final snapshot = await firestore
          .collection('discussions')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => DiscussionModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Failed to fetch discussions: ${e.toString()}');
    }
  }

  @override
  Future<void> createDiscussion(DiscussionModel discussion) async {
    try {
      await firestore.collection('discussions').add(discussion.toJson());
    } catch (e) {
      throw ServerException(message: 'Failed to post discussion: ${e.toString()}');
    }
  }

  @override
  Stream<List<CommentModel>> getCommentsStream(String discussionId) {
    return firestore
        .collection('discussions')
        .doc(discussionId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommentModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> addComment(String discussionId, CommentModel comment) async {
    try {
      await firestore
          .collection('discussions')
          .doc(discussionId)
          .collection('comments')
          .add(comment.toFirestore());
    } catch (e) {
      throw ServerException(message: 'Failed to post comment: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteDiscussion(String discussionId) async {
    try {
      await firestore.collection('discussions').doc(discussionId).delete();
    } catch (e) {
      throw ServerException(message: 'Failed to delete discussion: ${e.toString()}');
    }
  }
}
