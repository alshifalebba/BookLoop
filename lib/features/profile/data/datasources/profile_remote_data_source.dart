import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../features/books/data/models/book_model.dart';
import '../../../../features/books/domain/entities/book_entity.dart';

abstract class ProfileRemoteDataSource {
  Future<void> saveBook(String userId, BookEntity book);
  Future<void> unsaveBook(String userId, String bookId);
  Future<List<BookModel>> getSavedBooks(String userId);
  Future<void> updateReadingProgress(
    String userId,
    String bookId,
    int currentPage,
    int totalPages,
  );
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? bio,
    String? photoUrl,
  });
  Future<String> uploadProfileImage(String userId, File imageFile);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ProfileRemoteDataSourceImpl({
    required this.firestore,
    required this.storage,
  });

  @override
  Future<void> updateReadingProgress(
    String userId,
    String bookId,
    int currentPage,
    int totalPages,
  ) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('saved_books')
        .doc(bookId)
        .update({
      'currentPage': currentPage,
      'totalPages': totalPages,
    });
  }

  @override
  Future<void> saveBook(String userId, BookEntity book) async {
    // Save the entire BookModel so it displays flawlessly without needing extra fetches.
    final bookModel = BookModel.fromEntity(book);
    await firestore
        .collection('users')
        .doc(userId)
        .collection('saved_books')
        .doc(book.id)
        .set(bookModel.toJson());
  }

  @override
  Future<void> unsaveBook(String userId, String bookId) async {
    await firestore
        .collection('users')
        .doc(userId)
        .collection('saved_books')
        .doc(bookId)
        .delete();
  }

  @override
  Future<List<BookModel>> getSavedBooks(String userId) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('saved_books')
        .get();

    return snapshot.docs
        .map((doc) => BookModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? bio,
    String? photoUrl,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (bio != null) data['bio'] = bio;
    if (photoUrl != null) data['photoUrl'] = photoUrl;

    if (data.isNotEmpty) {
      await firestore.collection('users').doc(userId).update(data);
    }
  }

  @override
  Future<String> uploadProfileImage(String userId, File imageFile) async {
    final ref = storage.ref().child('profile_images').child('$userId.jpg');
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }
}
