import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../models/book_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<BookModel>> getBooks(String query);
  Future<List<BookModel>> getMalayalamBooks();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final http.Client client;
  final FirebaseFirestore firestore;

  HomeRemoteDataSourceImpl({
    required this.client,
    required this.firestore,
  });

  @override
  Future<List<BookModel>> getBooks(String query) async {
    // If the query is default or broad, focus it on high-quality fiction
    String effectiveQuery = query;
    if (query.isEmpty || query.toLowerCase().contains('mystery') || query.contains('The Alchemist')) {
      effectiveQuery = 'intitle:The Alchemist|Dracula|To Kill a Mockingbird|The Book Thief|The Kite Runner|Pride and Prejudice';
    }

    try {
      final results = await _fetchFromUrl(ApiEndpoints.discoverBooks(effectiveQuery));
      
      // Secondary filter: Remove items that look like "Library" records or "Academic" papers
      final filteredResults = results.where((book) {
        final title = book.title.toLowerCase();
        final desc = book.description.toLowerCase();
        return !title.contains('library') && 
               !title.contains('catalog') && 
               !desc.contains('academic') &&
               !desc.contains('repository');
      }).toList();

      if (filteredResults.length < 3) {
        return _getCuratedFallback();
      }

      return filteredResults;
    } catch (e) {
      return _getCuratedFallback();
    }
  }

  @override
  Future<List<BookModel>> getMalayalamBooks() async {
    try {
      // 🚨 CRITICAL FIX: Sourcing exclusively from Firestore. 
      // No more API fallbacks for regional literature.
      final snapshot = await firestore
          .collection('malayalam_books')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      // Return empty list on failure to allow UI to show 'Empty' state 
      // instead of old/junk API data.
      return [];
    }
  }

  Future<List<BookModel>> _fetchFromUrl(String url) async {
    try {
      final response = await client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List<dynamic>? ?? [];
        return items.map((item) => BookModel.fromJson(item)).toList();
      } else {
        throw ServerException(message: 'Failed to fetch volumes.');
      }
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  /// Curated list of high-quality fiction for the Home Discover section.
  List<BookModel> _getCuratedFallback() {
    return [
      const BookModel(
        id: 'fallback-001',
        title: 'The Alchemist',
        authors: ['Paulo Coelho'],
        description: 'A global phenomenon, The Alchemist has been read and loved by over sixty-two million readers...',
        thumbnailUrl: 'https://m.media-amazon.com/images/I/71aFt4+OTOL.jpg',
        rating: 4.8,
        pageCount: 163,
        source: 'api',
      ),
      const BookModel(
        id: 'fallback-002',
        title: 'Dracula',
        authors: ['Bram Stoker'],
        description: 'The archetype of the vampire and the most famous gothic horror novel of all time.',
        thumbnailUrl: 'https://m.media-amazon.com/images/I/81pP6L29zXL.jpg',
        rating: 4.7,
        pageCount: 418,
        source: 'api',
      ),
      const BookModel(
        id: 'fallback-003',
        title: 'The Midnight Library',
        authors: ['Matt Haig'],
        description: 'Somewhere out beyond the edge of the universe there is a library that contains an infinite number of books...',
        thumbnailUrl: 'https://m.media-amazon.com/images/I/81E6V04xTNL.jpg',
        rating: 4.6,
        pageCount: 304,
        source: 'api',
      ),
      const BookModel(
        id: 'fallback-004',
        title: 'To Kill a Mockingbird',
        authors: ['Harper Lee'],
        description: 'A gripping, heart-wrenching, and wholly remarkable tale of coming-of-age in a South poisoned by virulent prejudice.',
        thumbnailUrl: 'https://m.media-amazon.com/images/I/81gepf1eMqL.jpg',
        rating: 4.9,
        pageCount: 324,
        source: 'api',
      ),
      const BookModel(
        id: 'fallback-005',
        title: 'Pride and Prejudice',
        authors: ['Jane Austen'],
        description: 'A classic novel of manners, marriage, and money in Regency England.',
        thumbnailUrl: 'https://m.media-amazon.com/images/I/81OthjkJBuL.jpg',
        rating: 4.8,
        pageCount: 432,
        source: 'api',
      ),
    ];
  }
}
