/// Base exception class
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => 'AppException: $message';
}

/// Server exception (API errors)
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});

  @override
  String toString() => 'ServerException: $message (Status: $statusCode)';
}

/// Network exception (no internet, timeout)
class NetworkException extends AppException {
  const NetworkException(super.message);

  @override
  String toString() => 'NetworkException: $message';
}

/// Cache exception (local storage errors)
class CacheException extends AppException {
  const CacheException(super.message);

  @override
  String toString() => 'CacheException: $message';
}

/// Authentication exception
class AuthException extends AppException {
  const AuthException(super.message, {super.statusCode});

  @override
  String toString() => 'AuthException: $message';
}

/// Validation exception
class ValidationException extends AppException {
  const ValidationException(super.message);

  @override
  String toString() => 'ValidationException: $message';
}

/// WebSocket exception
class WebSocketException extends AppException {
  const WebSocketException(super.message);

  @override
  String toString() => 'WebSocketException: $message';
}

/// Wallet exception (deep link issues)
class WalletException extends AppException {
  const WalletException(super.message);

  @override
  String toString() => 'WalletException: $message';
}

/// Media exception (upload/download errors)
class MediaException extends AppException {
  const MediaException(super.message);

  @override
  String toString() => 'MediaException: $message';
}

/// Permission exception
class PermissionException extends AppException {
  const PermissionException(super.message);

  @override
  String toString() => 'PermissionException: $message';
}
