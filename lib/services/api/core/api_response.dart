import 'api_exception.dart';

/// Standard wrapper for API responses.
///
/// A server can either return `{ "data": T, ... }` or plain `T`.
/// This wrapper normalizes both cases and exposes [data] / [error].
class ApiResponse<T> {
  const ApiResponse._({
    this.data,
    this.error,
    this.statusCode,
    this.rawBody,
    this.isSuccess = false,
  });

  final T? data;
  final ApiException? error;
  final int? statusCode;
  final dynamic rawBody;
  final bool isSuccess;

  bool get hasError => error != null;

  factory ApiResponse.success({
    required T data,
    int? statusCode,
    dynamic rawBody,
  }) {
    return ApiResponse._(
      data: data,
      statusCode: statusCode,
      rawBody: rawBody,
      isSuccess: true,
    );
  }

  factory ApiResponse.failure({
    required ApiException error,
    int? statusCode,
    dynamic rawBody,
  }) {
    return ApiResponse._(
      error: error,
      statusCode: statusCode,
      rawBody: rawBody,
      isSuccess: false,
    );
  }

  /// Throws [error] if present, otherwise returns [data].
  T unwrap() {
    if (error != null) throw error!;
    if (data == null) {
      throw const ApiException(message: 'Response data is null');
    }
    return data as T;
  }

  R when<R>({
    required R Function(T data) success,
    required R Function(ApiException error) failure,
  }) {
    if (isSuccess && data != null) {
      return success(data as T);
    }
    return failure(error ?? const ApiException());
  }
}

/// Paginated list shape returned by most list endpoints.
class PaginatedList<T> {
  const PaginatedList({
    required this.items,
    this.page = 1,
    this.pageSize = 20,
    this.total = 0,
    this.hasMore = false,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
  final bool hasMore;

  PaginatedList<T> copyWith({
    List<T>? items,
    int? page,
    int? pageSize,
    int? total,
    bool? hasMore,
  }) {
    return PaginatedList<T>(
      items: items ?? this.items,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
