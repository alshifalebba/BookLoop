import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_entity.dart';

abstract class BooksRepository {
  Future<Either<Failure, List<BookEntity>>> getMalayalamBooks();
  Future<Either<Failure, List<BookEntity>>> searchBooks(String query);
  Future<Either<Failure, BookEntity>> getBookById(String id);
  
  // Phase A: API methods
  Future<Either<Failure, List<BookEntity>>> getApiBooks();
  Future<Either<Failure, List<BookEntity>>> searchApiBooks(String query);
}
