import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging in with email and password.
///
/// WHY use cases? Each use case represents ONE business action.
/// The BLoC calls the use case, not the repository directly.
///
/// Benefits:
/// - If login ever needs extra logic (analytics, rate limiting),
///   you add it here without touching the BLoC or Repository.
/// - Makes testing simple: mock one use case per test.
class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) {
    return repository.login(email: email, password: password);
  }
}
