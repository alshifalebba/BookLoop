import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../../../../core/error/failures.dart';

abstract class BooksApiRemoteDataSource {
  Future<List<BookModel>> getBooks();
  Future<List<BookModel>> searchBooks(String query);
}

class BooksApiRemoteDataSourceImpl implements BooksApiRemoteDataSource {
  final http.Client client;

  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';
  static const Duration _timeout = Duration(seconds: 15);

  BooksApiRemoteDataSourceImpl({required this.client});

  @override
  Future<List<BookModel>> getBooks() async {
    return await searchBooks('subject:fiction');
  }

  @override
  Future<List<BookModel>> searchBooks(String query) async {
    final effectiveQuery = query.trim().isEmpty ? 'subject:fiction' : query.trim();
    final encodedQuery = Uri.encodeComponent(effectiveQuery);
    final uri = Uri.parse('$_baseUrl?q=$encodedQuery&maxResults=20&langRestrict=en');

    debugPrint('[BooksAPI] GET $uri');

    try {
      final response = await client.get(uri).timeout(_timeout);

      debugPrint('[BooksAPI] Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return _parseBooks(response.body);
      } else if (response.statusCode == 403) {
        debugPrint('[BooksAPI] 403 body: ${response.body}');
        throw const ServerFailure(
          'Google Books API quota exceeded or API key required. Please try again later.',
        );
      } else if (response.statusCode == 429) {
        throw const ServerFailure(
          'Too many requests to Google Books. Please wait a moment and retry.',
        );
      } else {
        debugPrint('[BooksAPI] Error body: ${response.body}');
        throw ServerFailure(
          'Google Books API returned status ${response.statusCode}. Please try again.',
        );
      }
    } on ServerFailure {
      rethrow;
    } on SocketException catch (e) {
      debugPrint('[BooksAPI] SocketException: $e');
      throw const ServerFailure(
        'No internet connection. Please check your network and retry.',
      );
    } on HttpException catch (e) {
      debugPrint('[BooksAPI] HttpException: $e');
      throw ServerFailure('HTTP error: ${e.message}');
    } on FormatException catch (e) {
      debugPrint('[BooksAPI] FormatException (invalid JSON): $e');
      throw const ServerFailure(
        'Received an unexpected response from the server. Please retry.',
      );
    } catch (e) {
      // Catches TimeoutException, TlsException, etc.
      debugPrint('[BooksAPI] Unexpected error: $e');
      if (e.toString().contains('TimeoutException') ||
          e.toString().contains('Connection timed out')) {
        throw const ServerFailure(
          'Request timed out. Please check your connection and retry.',
        );
      }
      throw ServerFailure('Unexpected error: ${e.runtimeType} — $e');
    }
  }

  List<BookModel> _parseBooks(String body) {
    try {
      final Map<String, dynamic> data = json.decode(body) as Map<String, dynamic>;
      final items = data['items'];
      if (items == null) {
        debugPrint('[BooksAPI] API returned 200 but no items field.');
        return [];
      }
      final List<dynamic> itemList = items as List<dynamic>;
      debugPrint('[BooksAPI] Parsing ${itemList.length} items.');
      return itemList
          .map((item) {
            try {
              return BookModel.fromGoogleApi(item as Map<String, dynamic>);
            } catch (e) {
              debugPrint('[BooksAPI] Skipping malformed item: $e');
              return null;
            }
          })
          .whereType<BookModel>()
          .toList();
    } on FormatException catch (e) {
      debugPrint('[BooksAPI] JSON decode failed: $e');
      throw const ServerFailure(
        'Could not parse the book data. Please try again.',
      );
    }
  }
}
