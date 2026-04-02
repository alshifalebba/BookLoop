import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Stream<List<MessageModel>> getMessages(String bookId);
  Future<void> sendMessage(String bookId, MessageModel message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;

  ChatRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<MessageModel>> getMessages(String bookId) {
    return firestore
        .collection('books')
        .doc(bookId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MessageModel.fromSnapshot(doc)).toList());
  }

  @override
  Future<void> sendMessage(String bookId, MessageModel message) async {
    await firestore
        .collection('books')
        .doc(bookId)
        .collection('messages')
        .add(message.toJson());
  }
}
