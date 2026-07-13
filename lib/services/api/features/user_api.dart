import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/api_response.dart';

/// User profile and account API methods.
class UserApi {
  const UserApi(this._client);

  final ApiClient _client;

  Future<ApiResponse<JsonMap>> getProfile() async {
    return _client.get<JsonMap>(ApiEndpoints.userProfile);
  }

  Future<ApiResponse<JsonMap>> updateProfile(JsonMap body) async {
    return _client.patch<JsonMap>(ApiEndpoints.userProfile, body: body);
  }

  Future<ApiResponse<List<dynamic>>> getHistory() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userHistory,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getFavorites() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userFavorites,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getFollowing() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userFollowing,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getFollowers() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userFollowers,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getTasks() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userTasks,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> getWallet() async {
    return _client.get<JsonMap>(ApiEndpoints.userWallet);
  }

  Future<ApiResponse<List<dynamic>>> getGifts() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userGifts,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getBets() async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.userBets,
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }
}
