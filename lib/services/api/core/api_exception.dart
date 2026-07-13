/// Base exception for all API errors.
class ApiException implements Exception {
  const ApiException({
    this.message = 'Unknown API error',
    this.statusCode,
    this.body,
  });

  final String message;
  final int? statusCode;
  final dynamic body;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Network-level failure (no response from server).
class NetworkException extends ApiException {
  const NetworkException({super.message = 'Network error', super.body});
}

/// Server returned a non-2xx status code.
class ServerException extends ApiException {
  const ServerException({
    super.message = 'Server error',
    required super.statusCode,
    super.body,
  });
}

/// Parsing failure (malformed JSON or missing fields).
class ParseException extends ApiException {
  const ParseException({super.message = 'Parse error', super.body});
}

/// Unauthorized / token expired.
class UnauthorizedException extends ApiException {
  const UnauthorizedException({super.message = 'Unauthorized', super.body})
    : super(statusCode: 401);
}

/// Forbidden.
class ForbiddenException extends ApiException {
  const ForbiddenException({super.message = 'Forbidden', super.body})
    : super(statusCode: 403);
}

/// Resource not found.
class NotFoundException extends ApiException {
  const NotFoundException({super.message = 'Not found', super.body})
    : super(statusCode: 404);
}
