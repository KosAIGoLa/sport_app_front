import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/api_response.dart';

/// Authentication API methods.
class AuthApi {
  const AuthApi(this._client);

  final ApiClient _client;

  Future<ApiResponse<JsonMap>> login({
    required String phone,
    required String password,
  }) async {
    return _client.post<JsonMap>(
      ApiEndpoints.login,
      body: {'phone': phone, 'password': password},
    );
  }

  Future<ApiResponse<JsonMap>> register({
    required String phone,
    required String password,
  }) async {
    return _client.post<JsonMap>(
      ApiEndpoints.register,
      body: {'phone': phone, 'password': password},
    );
  }

  Future<ApiResponse<JsonMap>> refreshToken(String refreshToken) async {
    return _client.post<JsonMap>(
      ApiEndpoints.refreshToken,
      body: {'refreshToken': refreshToken},
    );
  }

  Future<ApiResponse<void>> logout() async {
    return _client.post(ApiEndpoints.logout);
  }
}
