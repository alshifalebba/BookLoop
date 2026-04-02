import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../books/domain/entities/book_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, void>> saveBook(String userId, BookEntity book);
  Future<Either<Failure, void>> unsaveBook(String userId, String bookId);
  Future<Either<Failure, List<BookEntity>>> getSavedBooks(String userId);
  Future<Either<Failure, void>> updateReadingProgress(
    String userId,
    String bookId,
    int currentPage,
    int totalPages,
  );
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? bio,
    String? photoUrl,
  });
  Future<Either<Failure, String>> uploadProfileImage(String userId, File imageFile);
}
