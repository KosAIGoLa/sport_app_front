import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/app_config.dart';
import 'api_cache.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';
import 'api_response.dart';

/// Type alias for JSON map bodies.
typedef JsonMap = Map<String, dynamic>;

/// Callbacks that can be registered to transform requests/responses.
class ApiClientInterceptors {
  ApiClientInterceptors({this.onRequest, this.onResponse, this.onError});

  final FutureOr<JsonMap> Function(String method, Uri url, JsonMap? body)?
  onRequest;
  final FutureOr<void> Function(http.Response response)? onResponse;
  final FutureOr<void> Function(ApiException error, http.Response? response)?
  onError;
}

/// Generic HTTP API client.
///
/// Example:
/// ```dart
/// final api = ApiClient();
/// final resp = await api.get<JsonMap>(ApiEndpoints.matchDetail('1'));
/// final match = resp.unwrap();
/// ```
class ApiClient {
  ApiClient({
    http.Client? client,
    this.timeout = AppConfig.apiTimeout,
    this.defaultHeaders = const {},
    this.interceptors,
    this.enableLogging = kDebugMode,
    this.maxRetries = 0,
    this.retryDelay = const Duration(milliseconds: 500),
    this.retryWhen = _defaultRetryWhen,
    ApiCache? cache,
  }) : _client = client ?? http.Client(),
       _cache = cache ?? ApiCache();

  final http.Client _client;
  final Duration timeout;
  final JsonMap defaultHeaders;
  final ApiClientInterceptors? interceptors;
  final bool enableLogging;

  /// Maximum number of retries for transient failures.
  final int maxRetries;

  /// Delay between retries (simple linear backoff).
  final Duration retryDelay;

  /// Decide whether an error/response should be retried.
  final bool Function(ApiException error, int attempt) retryWhen;

  final ApiCache _cache;

  /// Expose cache so callers can invalidate or inspect entries.
  ApiCache get cache => _cache;

  String? _authToken;

  static bool _defaultRetryWhen(ApiException error, int attempt) {
    return error is NetworkException ||
        (error is ServerException &&
            error.statusCode != null &&
            error.statusCode! >= 500);
  }

  void setAuthToken(String? token) {
    _authToken = token;
  }

  void _log(String message) {
    if (enableLogging) developer.log(message, name: 'ApiClient');
  }

  Map<String, String> _buildHeaders({JsonMap? extra}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    for (final entry in defaultHeaders.entries) {
      headers[entry.key] = entry.value.toString();
    }
    if (extra != null) {
      for (final entry in extra.entries) {
        headers[entry.key] = entry.value.toString();
      }
    }
    return headers;
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
    String? cacheKey,
    Duration? cacheTtl,
  }) async {
    final effectiveKey = cacheKey ?? _cacheKey(path, queryParameters);
    if (cacheTtl != null) {
      final cached = _cache.get<T>(effectiveKey);
      if (cached != null) {
        _log('GET $path cache hit');
        return cached;
      }
    }

    final response = await _request<T>(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      parser: parser,
    );

    if (cacheTtl != null && response.isSuccess) {
      _cache.set<T>(effectiveKey, response, cacheTtl);
    }
    return response;
  }

  String _cacheKey(String path, JsonMap? queryParameters) {
    if (queryParameters == null || queryParameters.isEmpty) return path;
    final sorted = queryParameters.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final query = sorted.map((e) => '${e.key}=${e.value}').join('&');
    return '$path?$query';
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    JsonMap? body,
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
  }) async {
    return _request<T>(
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      parser: parser,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    JsonMap? body,
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
  }) async {
    return _request<T>(
      method: 'PUT',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      parser: parser,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    JsonMap? body,
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
  }) async {
    return _request<T>(
      method: 'PATCH',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      parser: parser,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    JsonMap? body,
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
  }) async {
    return _request<T>(
      method: 'DELETE',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
      parser: parser,
    );
  }

  Future<ApiResponse<T>> _request<T>({
    required String method,
    required String path,
    JsonMap? body,
    JsonMap? queryParameters,
    JsonMap? headers,
    T Function(dynamic json)? parser,
  }) async {
    Uri uri;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      uri = Uri.parse(path);
    } else {
      uri = Uri.parse('${ApiEndpoints.baseUrl}$path');
    }
    if (queryParameters != null && queryParameters.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParameters);
    }

    final mergedHeaders = _buildHeaders(extra: headers);
    JsonMap? outgoingBody = body;

    try {
      if (interceptors?.onRequest != null) {
        outgoingBody = await interceptors!.onRequest!(
          method,
          uri,
          outgoingBody,
        );
      }
    } catch (e) {
      developer.log('request interceptor error: $e', name: 'ApiClient');
    }

    final encodedBody = outgoingBody == null ? null : jsonEncode(outgoingBody);
    _log('$method $uri ${encodedBody ?? ''}');

    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      if (attempt > 0) {
        _log('$method $uri retry attempt $attempt/$maxRetries');
        await Future<void>.delayed(retryDelay);
      }

      final result = await _executeAttempt<T>(
        method: method,
        uri: uri,
        headers: mergedHeaders,
        body: encodedBody,
        parser: parser,
      );

      if (result.isSuccess) return result;

      final shouldRetry =
          attempt < maxRetries &&
          result.error != null &&
          retryWhen(result.error!, attempt);
      if (!shouldRetry) return result;
    }

    // Unreachable; loop always returns inside.
    return _fail<T>(const ApiException(message: 'Unexpected request failure'));
  }

  Future<ApiResponse<T>> _executeAttempt<T>({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
    T Function(dynamic json)? parser,
  }) async {
    http.Response response;
    try {
      response = await _sendRequest(
        method: method,
        uri: uri,
        headers: headers,
        body: body,
      );
    } on TimeoutException {
      _log('$method $uri timeout');
      return _fail<T>(const NetworkException(message: 'Request timeout'));
    } catch (e) {
      _log('$method $uri network error: $e');
      return _fail<T>(NetworkException(message: 'Network error: $e'));
    }

    _log('$method $uri → ${response.statusCode}');

    try {
      await interceptors?.onResponse?.call(response);
    } catch (e) {
      developer.log('response interceptor error: $e', name: 'ApiClient');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decoded = _decodeBody(response.body);
        final payload = _extractPayload(decoded);
        final parsed = parser != null ? parser(payload) : payload as T;
        return ApiResponse.success(
          data: parsed,
          statusCode: response.statusCode,
          rawBody: decoded,
        );
      } catch (e) {
        return _fail<T>(
          ParseException(message: 'Parse error: $e'),
          statusCode: response.statusCode,
          body: response.body,
        );
      }
    }

    final exception = _exceptionFromStatus(
      statusCode: response.statusCode,
      body: response.body,
    );
    _log('$method $uri error ${response.statusCode}: ${response.body}');
    await _notifyError(exception, response);
    return _fail<T>(
      exception,
      statusCode: response.statusCode,
      body: response.body,
    );
  }

  Future<http.Response> _sendRequest({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? body,
  }) async {
    switch (method) {
      case 'GET':
        return _client.get(uri, headers: headers).timeout(timeout);
      case 'POST':
        return _client.post(uri, headers: headers, body: body).timeout(timeout);
      case 'PUT':
        return _client.put(uri, headers: headers, body: body).timeout(timeout);
      case 'PATCH':
        return _client
            .patch(uri, headers: headers, body: body)
            .timeout(timeout);
      case 'DELETE':
        return _client
            .delete(uri, headers: headers, body: body)
            .timeout(timeout);
      default:
        throw UnsupportedError('HTTP method $method not supported');
    }
  }

  dynamic _decodeBody(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  dynamic _extractPayload(dynamic decoded) {
    if (decoded is JsonMap && decoded.containsKey('data')) {
      return decoded['data'];
    }
    return decoded;
  }

  ApiException _exceptionFromStatus({
    required int statusCode,
    required String body,
  }) {
    final decoded = _decodeBody(body);
    final message = decoded is JsonMap ? decoded['message']?.toString() : null;
    switch (statusCode) {
      case 401:
        return UnauthorizedException(
          message: message ?? 'Unauthorized',
          body: decoded,
        );
      case 403:
        return ForbiddenException(
          message: message ?? 'Forbidden',
          body: decoded,
        );
      case 404:
        return NotFoundException(
          message: message ?? 'Not found',
          body: decoded,
        );
      default:
        return ServerException(
          message: message ?? 'Server error $statusCode',
          statusCode: statusCode,
          body: decoded,
        );
    }
  }

  ApiResponse<T> _fail<T>(
    ApiException exception, {
    int? statusCode,
    dynamic body,
  }) {
    return ApiResponse.failure(
      error: exception,
      statusCode: statusCode,
      rawBody: body,
    );
  }

  Future<void> _notifyError(ApiException error, http.Response response) async {
    try {
      await interceptors?.onError?.call(error, response);
    } catch (e) {
      developer.log('error interceptor error: $e', name: 'ApiClient');
    }
  }

  void dispose() {
    _client.close();
  }
}
