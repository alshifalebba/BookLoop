import 'package:equatable/equatable.dart';

/// Base failure class for the app.
///
/// WHY: In Clean Architecture, we don't throw raw exceptions across layers.
/// Instead, the Data layer catches exceptions and converts them into Failure
/// objects using `Either<Failure, SuccessType>` from dartz.
///
/// This lets the BLoC layer handle errors without knowing about Firebase,
/// HTTP, or any specific data source.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Failure from a remote server (Firebase, Google Books API).
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'A server error occurred. Please try again.']);
}

/// Failure due to network issues (no internet, timeout).
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Please check your network.']);
}

/// Failure from authentication operations.
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.']);
}

/// Failure from local cache/storage operations.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error occurred.']);
}
