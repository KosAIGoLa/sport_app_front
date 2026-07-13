import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/api_response.dart';

/// Community / notification / search API methods.
class CommunityApi {
  const CommunityApi(this._client);

  final ApiClient _client;

  Future<ApiResponse<List<dynamic>>> getPosts({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.posts,
      queryParameters: {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      },
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> getPostDetail(String id) async {
    return _client.get<JsonMap>(ApiEndpoints.postDetail(id));
  }

  Future<ApiResponse<JsonMap>> createPost(JsonMap body) async {
    return _client.post<JsonMap>(ApiEndpoints.posts, body: body);
  }

  Future<ApiResponse<List<dynamic>>> getComments(String postId) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.postComments(postId),
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getNotifications() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.notifications,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> markNotificationsRead() async {
    return _client.post<JsonMap>(ApiEndpoints.markNotificationsRead);
  }

  Future<ApiResponse<List<dynamic>>> search(String keyword) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.search,
      queryParameters: {'q': keyword},
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }
}
