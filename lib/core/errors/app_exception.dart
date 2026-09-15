class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'AppException(message: $message, statusCode: $statusCode)';
}

class NetworkUnavailableException extends AppException {
  const NetworkUnavailableException([super.message = 'No internet connection available.']);
}

class SessionExpiredException extends AppException {
  const SessionExpiredException([super.message = 'Your session has expired. Please sign in again.']);
}

class SyncConflictException extends AppException {
  const SyncConflictException(super.message, this.entityId, this.entityType);

  final String entityId;
  final String entityType;
}
