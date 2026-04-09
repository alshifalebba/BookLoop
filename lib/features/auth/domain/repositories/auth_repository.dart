import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, UserEntity>> getCurrentUser();

  // New: Profile updates
  Future<Either<Failure, void>> updateProfile({
    required String name,
    String? bio,
    String? photoUrl,
  });

  Future<Either<Failure, void>> updateEmail(String email);

  Future<Either<Failure, String>> uploadProfileImage(dynamic imageFile); // Dynamic for cross-platform compatibility
}
