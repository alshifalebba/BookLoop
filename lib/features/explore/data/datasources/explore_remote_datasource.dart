import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../home/data/models/book_model.dart';
abstract class ExploreRemoteDataSource {
  Future<List<BookModel>> searchBooks(String query);
  Future<List<BookModel>> searchFirestoreBooks(String query);
  Future<List<BookModel>> getBooksByCategory(String category);
}


class ExploreRemoteDataSourceImpl implements ExploreRemoteDataSource {
  final http.Client client;
  final FirebaseFirestore firestore;

  ExploreRemoteDataSourceImpl({
    required this.client,
    required this.firestore,
  });

  @override
  Future<List<BookModel>> searchBooks(String query) async {
    return _fetchFromUrl(ApiEndpoints.searchVolumes(query));
  }

  @override
  Future<List<BookModel>> searchFirestoreBooks(String query) async {
    try {
      final snapshot = await firestore
          .collection('malayalam_books')
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return snapshot.docs
          .map((doc) => BookModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Firestore search failed: ${e.toString()}');
    }
  }

  @override
  Future<List<BookModel>> getBooksByCategory(String category) async {
    if (category.toLowerCase() == 'malayalam') {
      try {
        final snapshot = await firestore
            .collection('malayalam_books')
            .orderBy('createdAt', descending: true)
            .get();

        if (snapshot.docs.isNotEmpty) {
          return snapshot.docs
              .map((doc) => BookModel.fromFirestore(doc.data(), doc.id))
              .toList();
        }
      } catch (e) {
        // Fallback to API if Firestore fails
      }
      return _fetchFromUrl(ApiEndpoints.searchVolumesByLanguage('fiction', langRestrict: 'ml'));
    }

    return _fetchFromUrl(ApiEndpoints.searchVolumes('subject:$category'));
  }

  Future<List<BookModel>> _fetchFromUrl(String url) async {
    try {
      final response = await client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List<dynamic>? ?? [];
        return items.map((item) => BookModel.fromJson(item)).toList();
      } else {
        throw ServerException(message: 'Failed to fetch search results.');
      }
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }
}
