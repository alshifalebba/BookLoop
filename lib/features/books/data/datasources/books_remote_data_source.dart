import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book_model.dart';

abstract class BooksRemoteDataSource {
  Future<List<BookModel>> getBooks();
  Future<List<BookModel>> searchBooks(String query);
  Future<BookModel> getBookById(String id);
}

class BooksRemoteDataSourceImpl implements BooksRemoteDataSource {
  final FirebaseFirestore firestore;

  BooksRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<BookModel>> getBooks() async {
    final querySnapshot = await firestore
        .collection('books')
        .where('language', isEqualTo: 'Malayalam')
        .get();

    if (querySnapshot.docs.isEmpty) {
      // Seed data if empty
      await _seedDummyBooks();
      final newSnapshot = await firestore
          .collection('books')
          .where('language', isEqualTo: 'Malayalam')
          .get();
      return newSnapshot.docs
          .map((doc) => BookModel.fromJson(doc.data(), doc.id))
          .toList();
    }

    return querySnapshot.docs
        .map((doc) => BookModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<BookModel>> searchBooks(String query) async {
    // Basic search simulation across fields
    final querySnapshot = await firestore
        .collection('books')
        .where('language', isEqualTo: 'Malayalam')
        .get();
    
    final books = querySnapshot.docs
        .map((doc) => BookModel.fromJson(doc.data(), doc.id))
        .toList();

    if (query.isEmpty) return books;

    return books.where((book) {
      final titleMatch = book.title.toLowerCase().contains(query.toLowerCase());
      final authorMatch = book.author.toLowerCase().contains(query.toLowerCase());
      return titleMatch || authorMatch;
    }).toList();
  }

  @override
  Future<BookModel> getBookById(String id) async {
    final doc = await firestore.collection('books').doc(id).get();
    if (!doc.exists) throw Exception('Book not found');
    return BookModel.fromJson(doc.data()!, doc.id);
  }

  Future<void> _seedDummyBooks() async {
    final dummyBooks = [
      const BookModel(
        id: '',
        title: 'Aadujeevitham',
        author: 'Benyamin',
        coverImage: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1311283626i/11388835.jpg',
        description: 'A novel based on the real-life story of Najeeb, a Malayali immigrant worker in Saudi Arabia.',
        genre: 'Fiction',
        averageRating: 4.8,
        reviewCount: 1540,
        language: 'Malayalam',
        source: 'firestore',
      ),
      const BookModel(
        id: '',
        title: 'Randamoozham',
        author: 'M.T. Vasudevan Nair',
        coverImage: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1330335756i/10756770.jpg',
        description: 'A retelling of the Indian epic Mahabharata from the perspective of Bhima, the second Pandava.',
        genre: 'Mythology',
        averageRating: 4.9,
        reviewCount: 2100,
        language: 'Malayalam',
        source: 'firestore',
      ),
      const BookModel(
        id: '',
        title: 'Chemmeen',
        author: 'Thakazhi Sivasankara Pillai',
        coverImage: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1360057088i/6090760.jpg',
        description: 'A tragic love story set against the backdrop of a fishing village in Kerala, highlighting social taboos.',
        genre: 'Romance',
        averageRating: 4.6,
        reviewCount: 1250,
        language: 'Malayalam',
        source: 'firestore',
      ),
      const BookModel(
        id: '',
        title: 'Manju',
        author: 'M.T. Vasudevan Nair',
        coverImage: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1376326164i/11833139.jpg',
        description: 'A beautiful narrative set in Nainital, dealing with loneliness, hope, and waiting.',
        genre: 'Literary Fiction',
        averageRating: 4.5,
        reviewCount: 890,
        language: 'Malayalam',
        source: 'firestore',
      ),
      const BookModel(
        id: '',
        title: 'Balyakalasakhi',
        author: 'Vaikom Muhammad Basheer',
        coverImage: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1344238548i/10777558.jpg',
        description: 'A classic story of childhood love and heartbreak of Majeed and Suhra.',
        genre: 'Classic',
        averageRating: 4.7,
        reviewCount: 1780,
        language: 'Malayalam',
        source: 'firestore',
      ),
    ];

    final batch = firestore.batch();
    for (var book in dummyBooks) {
      final docRef = firestore.collection('books').doc();
      batch.set(docRef, book.toJson());
    }
    await batch.commit();
  }
}
