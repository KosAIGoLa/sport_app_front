import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/api_response.dart';

/// Match / schedule / standings API methods.
class MatchApi {
  const MatchApi(this._client);

  final ApiClient _client;

  Future<ApiResponse<JsonMap>> getDetail(String id) async {
    return _client.get<JsonMap>(ApiEndpoints.matchDetail(id));
  }

  Future<ApiResponse<List<dynamic>>> getEvents(String id) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.matchEvents(id),
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> getStats(String id) async {
    return _client.get<JsonMap>(ApiEndpoints.matchStats(id));
  }

  Future<ApiResponse<JsonMap>> getLineup(String id) async {
    return _client.get<JsonMap>(ApiEndpoints.matchLineup(id));
  }

  Future<ApiResponse<List<dynamic>>> getLiveStreams(String id) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.matchLiveStreams(id),
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<List<dynamic>>> getSchedule({
    required String date,
    String? sport,
    String? league,
  }) async {
    return _client.get<List<dynamic>>(
      ApiEndpoints.schedule,
      queryParameters: {'date': date, 'sport': sport, 'league': league},
      parser: (json) => json is List<dynamic> ? json : <dynamic>[],
    );
  }

  Future<ApiResponse<JsonMap>> getStandings({
    String? league,
    String? season,
  }) async {
    return _client.get<JsonMap>(
      ApiEndpoints.standings,
      queryParameters: {'league': league, 'season': season},
    );
  }
}
