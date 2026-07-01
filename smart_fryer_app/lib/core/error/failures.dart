class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class CommandValidationException extends AppException {
  const CommandValidationException(super.message);
}

class ParsingException extends AppException {
  const ParsingException(super.message);
}
