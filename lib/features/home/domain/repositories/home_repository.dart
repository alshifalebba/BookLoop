import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_entity.dart';

abstract class HomeRepository {
  /// Fetch a list of books based on a search query or category (like 'Discover').
  Future<Either<Failure, List<BookEntity>>> getDiscoverBooks(String query);

  /// Fetch Malayalam books specifically.
  Future<Either<Failure, List<BookEntity>>> getMalayalamPicks();
}
