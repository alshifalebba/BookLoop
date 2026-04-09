import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/saved_book_model.dart';
import '../../../../core/error/exceptions.dart';

abstract class SavedBooksRemoteDataSource {
  Future<List<SavedBookModel>> getSavedBooks(String userId);
  Future<void> saveBook(String userId, SavedBookModel book);
  Future<void> unsaveBook(String userId, String bookId);
  Future<bool> isBookSaved(String userId, String bookId);
}

class SavedBooksRemoteDataSourceImpl implements SavedBooksRemoteDataSource {
  final FirebaseFirestore firestore;

  SavedBooksRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<SavedBookModel>> getSavedBooks(String userId) async {
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('saved_books')
          .orderBy('savedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => SavedBookModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> saveBook(String userId, SavedBookModel book) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('saved_books')
          .doc(book.id)
          .set(book.toFirestore());
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> unsaveBook(String userId, String bookId) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('saved_books')
          .doc(bookId)
          .delete();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> isBookSaved(String userId, String bookId) async {
    try {
      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('saved_books')
          .doc(bookId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
