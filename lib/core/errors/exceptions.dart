/// Base exception class for all app exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

/// Authentication related exceptions
class AuthException extends AppException {
  const AuthException(super.message, [super.code]);

  factory AuthException.fromCode(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthException('No user found with this email.');
      case 'wrong-password':
        return const AuthException('Incorrect password.');
      case 'email-already-in-use':
        return const AuthException('An account already exists with this email.');
      case 'invalid-email':
        return const AuthException('Invalid email address.');
      case 'weak-password':
        return const AuthException('Password is too weak.');
      case 'user-disabled':
        return const AuthException('This account has been disabled.');
      case 'too-many-requests':
        return const AuthException('Too many attempts. Please try again later.');
      case 'operation-not-allowed':
        return const AuthException('This operation is not allowed.');
      case 'requires-recent-login':
        return const AuthException('Please log in again to continue.');
      default:
        return AuthException('Authentication error: $code', code);
    }
  }
}

/// Network related exceptions
class NetworkException extends AppException {
  const NetworkException([String message = 'Network error occurred'])
      : super(message);
}

/// Server related exceptions
class ServerException extends AppException {
  const ServerException([String message = 'Server error occurred'])
      : super(message);
}

/// Cache related exceptions
class CacheException extends AppException {
  const CacheException([String message = 'Cache error occurred'])
      : super(message);
}

/// Validation related exceptions
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Permission related exceptions
class PermissionException extends AppException {
  const PermissionException([String message = 'Permission denied'])
      : super(message);
}

/// Not found exceptions
class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found'])
      : super(message);
}

/// Storage related exceptions
class StorageException extends AppException {
  const StorageException([String message = 'Storage error occurred'])
      : super(message);

  factory StorageException.fromCode(String code) {
    switch (code) {
      case 'object-not-found':
        return const StorageException('File not found.');
      case 'unauthorized':
        return const StorageException('Not authorized to access this file.');
      case 'canceled':
        return const StorageException('Upload was cancelled.');
      case 'unknown':
        return const StorageException('Unknown storage error occurred.');
      case 'quota-exceeded':
        return const StorageException('Storage quota exceeded.');
      case 'unauthenticated':
        return const StorageException('User is not authenticated.');
      default:
        return StorageException('Storage error: $code', code);
    }
  }
}

/// Firestore related exceptions
class FirestoreException extends AppException {
  const FirestoreException([String message = 'Database error occurred'])
      : super(message);

  factory FirestoreException.fromCode(String code) {
    switch (code) {
      case 'permission-denied':
        return const FirestoreException('Permission denied.');
      case 'not-found':
        return const FirestoreException('Document not found.');
      case 'already-exists':
        return const FirestoreException('Document already exists.');
      case 'resource-exhausted':
        return const FirestoreException('Quota exceeded.');
      case 'failed-precondition':
        return const FirestoreException('Operation precondition failed.');
      case 'unavailable':
        return const FirestoreException('Service unavailable. Please try again.');
      case 'unauthenticated':
        return const FirestoreException('User not authenticated.');
      default:
        return FirestoreException('Database error: $code', code);
    }
  }
}

/// Timeout exception
class TimeoutException extends AppException {
  const TimeoutException([String message = 'Operation timed out'])
      : super(message);
}

/// Invalid data exception
class InvalidDataException extends AppException {
  const InvalidDataException([String message = 'Invalid data received'])
      : super(message);
}

/// Conflict exception (e.g., duplicate data)
class ConflictException extends AppException {
  const ConflictException([String message = 'Conflict occurred'])
      : super(message);
}
