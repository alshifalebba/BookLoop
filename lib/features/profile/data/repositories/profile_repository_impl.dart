import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../books/domain/entities/book_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> saveBook(String userId, BookEntity book) async {
    try {
      await remoteDataSource.saveBook(userId, book);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unsaveBook(String userId, String bookId) async {
    try {
      await remoteDataSource.unsaveBook(userId, bookId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BookEntity>>> getSavedBooks(String userId) async {
    try {
      final books = await remoteDataSource.getSavedBooks(userId);
      return Right(books.cast<BookEntity>());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, void>> updateReadingProgress(
    String userId,
    String bookId,
    int currentPage,
    int totalPages,
  ) async {
    try {
      await remoteDataSource.updateReadingProgress(
        userId,
        bookId,
        currentPage,
        totalPages,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? bio,
    String? photoUrl,
  }) async {
    try {
      await remoteDataSource.updateProfile(
        userId: userId,
        name: name,
        bio: bio,
        photoUrl: photoUrl,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProfileImage(String userId, File imageFile) async {
    try {
      final imageUrl = await remoteDataSource.uploadProfileImage(userId, imageFile);
      return Right(imageUrl);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
