import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../home/domain/entities/book_entity.dart';

abstract class ExploreRepository {
  /// Search books by query (title/author).
  Future<Either<Failure, List<BookEntity>>> searchBooks(String query);

  /// Get books filtered by language or category (special handling for 'ml').
  Future<Either<Failure, List<BookEntity>>> getBooksByCategory(String category);
}
