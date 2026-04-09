import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message_model.dart';

abstract class ChatRemoteDataSource {
  Stream<List<ChatMessageModel>> getMessages(String bookId);
  Future<void> sendMessage(String bookId, ChatMessageModel message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;

  ChatRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<ChatMessageModel>> getMessages(String bookId) {
    // Path: books_chats/{bookId}/messages/{messageId}
    return firestore
        .collection('books_chats')
        .doc(bookId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessageModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> sendMessage(String bookId, ChatMessageModel message) async {
    await firestore
        .collection('books_chats')
        .doc(bookId)
        .collection('messages')
        .add(message.toJson());
  }
}
