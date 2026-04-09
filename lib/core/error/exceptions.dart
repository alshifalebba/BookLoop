// Custom exceptions thrown inside the Data layer.
//
// WHY: We define our own exceptions so the Repository layer can catch
// them specifically and convert them into the correct Failure type.
//
// Flow: DataSource throws Exception → Repository catches → returns Failure

/// Thrown when a remote server returns an error or unexpected response.
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    this.message = 'Server error occurred',
    this.statusCode,
  });

  @override
  String toString() => 'ServerException($message, statusCode: $statusCode)';
}

/// Thrown when there is no internet connection or a timeout occurs.
class NetworkException implements Exception {
  final String message;

  const NetworkException([this.message = 'No internet connection']);

  @override
  String toString() => 'NetworkException($message)';
}

/// Thrown when local cache read/write fails.
class CacheException implements Exception {
  final String message;

  const CacheException([this.message = 'Cache error']);

  @override
  String toString() => 'CacheException($message)';
}
/// Thrown specifically for authentication failures (Firebase Auth errors).
class AuthException implements Exception {
  final String message;

  const AuthException({this.message = 'Authentication error occurred'});

  @override
  String toString() => 'AuthException($message)';
}
