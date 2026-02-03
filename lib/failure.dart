class Failure {
  Failure({
    required this.message,
    required this.customMessage,
    this.statusCode,
    this.stackTrace,
  });

  final int? statusCode;
  final String message;
  final StackTrace? stackTrace;
  final String? customMessage;

  @override
  String toString() =>
      'Failure(message: $message, customMessage: $customMessage, statusCode: $statusCode, stackTrace: $stackTrace)';
}
