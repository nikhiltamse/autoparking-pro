/// Custom app exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  AppException(this.message, {this.code, this.details});

  @override
  String toString() => message;
}

/// Network related exceptions
class NetworkException extends AppException {
  NetworkException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Authentication exceptions
class AuthException extends AppException {
  AuthException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Server exceptions
class ServerException extends AppException {
  ServerException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Cache exceptions
class CacheException extends AppException {
  CacheException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Not found exception
class NotFoundException extends AppException {
  NotFoundException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Timeout exception
class TimeoutException extends AppException {
  TimeoutException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}

/// Unauthorized exception
class UnauthorizedException extends AppException {
  UnauthorizedException(String message, {String? code, dynamic details})
      : super(message, code: code, details: details);
}
