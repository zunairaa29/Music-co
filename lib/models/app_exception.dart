class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() {
    final codePart = code == null ? '' : ' ($code)';
    return 'AppException$codePart: $message';
  }
}

class AuthRequiredException extends AppException {
  const AuthRequiredException([super.message = 'Authentication required.']);
}

class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code, super.cause});
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.code, super.cause});
}
