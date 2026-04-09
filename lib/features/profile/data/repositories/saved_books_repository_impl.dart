import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/saved_book_entity.dart';
import '../../domain/repositories/saved_books_repository.dart';
import '../datasources/saved_books_remote_datasource.dart';
import '../models/saved_book_model.dart';

class SavedBooksRepositoryImpl implements SavedBooksRepository {
  final SavedBooksRemoteDataSource remoteDataSource;
  final FirebaseAuth auth;

  SavedBooksRepositoryImpl({
    required this.remoteDataSource,
    required this.auth,
  });

  @override
  Future<Either<Failure, List<SavedBookEntity>>> getSavedBooks() async {
    try {
      final userId = auth.currentUser?.uid;
      if (userId == null) return Left(AuthFailure('User not authenticated'));

      final books = await remoteDataSource.getSavedBooks(userId);
      return Right(books);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveBook(SavedBookEntity book) async {
    try {
      final userId = auth.currentUser?.uid;
      if (userId == null) return Left(AuthFailure('User not authenticated'));

      final model = SavedBookModel(
        id: book.id,
        title: book.title,
        author: book.author,
        coverImage: book.coverImage,
        rating: book.rating,
        source: book.source,
        savedAt: book.savedAt,
      );

      await remoteDataSource.saveBook(userId, model);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unsaveBook(String bookId) async {
    try {
      final userId = auth.currentUser?.uid;
      if (userId == null) return Left(AuthFailure('User not authenticated'));

      await remoteDataSource.unsaveBook(userId, bookId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBookSaved(String bookId) async {
    try {
      final userId = auth.currentUser?.uid;
      if (userId == null) return const Right(false);

      final isSaved = await remoteDataSource.isBookSaved(userId, bookId);
      return Right(isSaved);
    } catch (e) {
      return Right(false);
    }
  }
}
