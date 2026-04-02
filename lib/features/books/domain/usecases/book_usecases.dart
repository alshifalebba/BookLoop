import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_entity.dart';
import '../repositories/books_repository.dart';

class GetMalayalamBooksUseCase {
  final BooksRepository repository;
  GetMalayalamBooksUseCase(this.repository);

  Future<Either<Failure, List<BookEntity>>> call() async {
    return await repository.getMalayalamBooks();
  }
}

class SearchBooksUseCase {
  final BooksRepository repository;
  SearchBooksUseCase(this.repository);

  Future<Either<Failure, List<BookEntity>>> call(String query) async {
    return await repository.searchBooks(query);
  }
}

class GetBookByIdUseCase {
  final BooksRepository repository;
  GetBookByIdUseCase(this.repository);

  Future<Either<Failure, BookEntity>> call(String id) async {
    return await repository.getBookById(id);
  }
}

class GetApiBooksUseCase {
  final BooksRepository repository;
  GetApiBooksUseCase(this.repository);

  Future<Either<Failure, List<BookEntity>>> call() async {
    return await repository.getApiBooks();
  }
}

class SearchApiBooksUseCase {
  final BooksRepository repository;
  SearchApiBooksUseCase(this.repository);

  Future<Either<Failure, List<BookEntity>>> call(String query) async {
    return await repository.searchApiBooks(query);
  }
}
