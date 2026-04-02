import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../books/domain/entities/book_entity.dart';
import '../repositories/profile_repository.dart';

class SaveBookUseCase {
  final ProfileRepository repository;
  SaveBookUseCase(this.repository);

  Future<Either<Failure, void>> call(String userId, BookEntity book) async {
    return await repository.saveBook(userId, book);
  }
}

class UnsaveBookUseCase {
  final ProfileRepository repository;
  UnsaveBookUseCase(this.repository);

  Future<Either<Failure, void>> call(String userId, String bookId) async {
    return await repository.unsaveBook(userId, bookId);
  }
}

class GetSavedBooksUseCase {
  final ProfileRepository repository;
  GetSavedBooksUseCase(this.repository);

  Future<Either<Failure, List<BookEntity>>> call(String userId) async {
    return await repository.getSavedBooks(userId);
  }
}

class UpdateProfileUseCase {
  final ProfileRepository repository;
  UpdateProfileUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    String? name,
    String? bio,
    String? photoUrl,
  }) async {
    return await repository.updateProfile(
      userId: userId,
      name: name,
      bio: bio,
      photoUrl: photoUrl,
    );
  }
}

class UploadProfileImageUseCase {
  final ProfileRepository repository;
  UploadProfileImageUseCase(this.repository);

  Future<Either<Failure, String>> call(String userId, File imageFile) async {
    return await repository.uploadProfileImage(userId, imageFile);
  }
}
