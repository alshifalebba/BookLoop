import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repositories/books_repository.dart';
import '../datasources/books_remote_data_source.dart';
import '../datasources/books_api_remote_data_source.dart';

class BooksRepositoryImpl implements BooksRepository {
  final BooksRemoteDataSource firestoreDataSource;
  final BooksApiRemoteDataSource apiDataSource;

  BooksRepositoryImpl({
    required this.firestoreDataSource,
    required this.apiDataSource,
  });

  @override
  Future<Either<Failure, List<BookEntity>>> getMalayalamBooks() async {
    try {
      final books = await firestoreDataSource.getBooks();
      return Right(books.cast<BookEntity>());
    } catch (e) {
      debugPrint('[BooksRepo] getMalayalamBooks error: $e');
      return Left(ServerFailure(e is ServerFailure ? e.message : e.toString()));
    }
  }

  /// NOTE: Firestore-level search (Malayalam books only).
  @override
  Future<Either<Failure, List<BookEntity>>> searchBooks(String query) async {
    try {
      final books = await firestoreDataSource.searchBooks(query);
      return Right(books.cast<BookEntity>());
    } catch (e) {
      debugPrint('[BooksRepo] searchBooks (Firestore) error: $e');
      return Left(ServerFailure(e is ServerFailure ? e.message : e.toString()));
    }
  }

  @override
  Future<Either<Failure, BookEntity>> getBookById(String id) async {
    try {
      final book = await firestoreDataSource.getBookById(id);
      return Right(book);
    } catch (e) {
      debugPrint('[BooksRepo] getBookById error: $e');
      return Left(ServerFailure(e is ServerFailure ? e.message : e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BookEntity>>> getApiBooks() async {
    try {
      final books = await apiDataSource.getBooks();
      return Right(books.cast<BookEntity>());
    } catch (e) {
      debugPrint('[BooksRepo] getApiBooks error: $e');
      return Left(ServerFailure(e is ServerFailure ? e.message : e.toString()));
    }
  }

  /// API-level search (Google Books). This is what the Discover section uses.
  @override
  Future<Either<Failure, List<BookEntity>>> searchApiBooks(String query) async {
    try {
      final books = await apiDataSource.searchBooks(query);
      return Right(books.cast<BookEntity>());
    } catch (e) {
      debugPrint('[BooksRepo] searchApiBooks error: $e');
      return Left(ServerFailure(e is ServerFailure ? e.message : e.toString()));
    }
  }
}
