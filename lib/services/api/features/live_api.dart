import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/api_response.dart';

/// Live stream API methods.
class LiveApi {
  const LiveApi(this._client);

  final ApiClient _client;

  Future<ApiResponse<List<dynamic>>> getStreams({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? sport,
  }) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.liveStreams,
      queryParameters: {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
        'category': category,
        'sport': sport,
      },
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> getStreamDetail(String id) async {
    return _client.get<JsonMap>(ApiEndpoints.liveStreamDetail(id));
  }

  Future<ApiResponse<List<dynamic>>> getCategories() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.liveCategories,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getHosts() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.liveHosts,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }
}
