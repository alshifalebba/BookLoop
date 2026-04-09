import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/saved_book_entity.dart';

abstract class SavedBooksRepository {
  Future<Either<Failure, List<SavedBookEntity>>> getSavedBooks();
  Future<Either<Failure, void>> saveBook(SavedBookEntity book);
  Future<Either<Failure, void>> unsaveBook(String bookId);
  Future<Either<Failure, bool>> isBookSaved(String bookId);
}
