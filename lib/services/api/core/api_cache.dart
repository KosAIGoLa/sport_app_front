import 'api_response.dart';

/// Cache entry for API responses.
class _CacheEntry<T> {
  _CacheEntry({required this.response, required this.expiresAt});

  final ApiResponse<T> response;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Simple in-memory cache with TTL for API responses.
class ApiCache {
  ApiCache();

  final _store = <String, _CacheEntry<dynamic>>{};

  /// Read a cached response if it exists and has not expired.
  ApiResponse<T>? get<T>(String key) {
    final entry = _store[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _store.remove(key);
      return null;
    }
    return entry.response as ApiResponse<T>;
  }

  /// Store a response with a TTL.
  void set<T>(String key, ApiResponse<T> response, Duration ttl) {
    _store[key] = _CacheEntry<T>(
      response: response,
      expiresAt: DateTime.now().add(ttl),
    );
  }

  /// Remove a single entry.
  void remove(String key) {
    _store.remove(key);
  }

  /// Clear all cached entries.
  void clear() {
    _store.clear();
  }

  /// Number of entries currently in cache.
  int get length => _store.length;
}
