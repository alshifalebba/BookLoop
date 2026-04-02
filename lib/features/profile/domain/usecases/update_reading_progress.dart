import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/profile_repository.dart';

class UpdateReadingProgressUseCase {
  final ProfileRepository repository;

  UpdateReadingProgressUseCase(this.repository);

  Future<Either<Failure, void>> call(UpdateReadingProgressParams params) async {
    return await repository.updateReadingProgress(
      params.userId,
      params.bookId,
      params.currentPage,
      params.totalPages,
    );
  }
}

class UpdateReadingProgressParams {
  final String userId;
  final String bookId;
  final int currentPage;
  final int totalPages;

  const UpdateReadingProgressParams({
    required this.userId,
    required this.bookId,
    required this.currentPage,
    required this.totalPages,
  });
}
