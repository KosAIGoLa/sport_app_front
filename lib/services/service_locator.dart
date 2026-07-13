import '../core/app_config.dart';
import 'api/api_service.dart';
import 'api/core/api_client.dart';
import 'api/features/auth_api.dart';
import 'api/features/community_api.dart';
import 'api/features/live_api.dart';
import 'api/features/match_api.dart';
import 'api/features/user_api.dart';
import 'websocket/match_live_service.dart';

/// Lightweight service locator for the app.
///
/// Registers and exposes singleton services so they can be accessed
/// from anywhere without passing instances through the widget tree.
///
/// Call [init] once at app startup, then use:
/// ```dart
/// ServiceLocator.init(token: userToken);
/// final resp = await ServiceLocator.api.match.getDetail('1');
/// ```
class ServiceLocator {
  ServiceLocator._();

  static ApiService? _api;

  static ApiService get api => _api ??= ApiService();

  static void init({ApiService? api, String? apiToken}) {
    _api = api ?? ApiService();
    if (apiToken != null) _api!.setAuthToken(apiToken);
  }

  static void reset() {
    _api?.dispose();
    _api = null;
  }

  static ApiClient get client => api.client;

  static AuthApi get authApi => api.auth;
  static LiveApi get liveApi => api.live;
  static MatchApi get matchApi => api.match;
  static UserApi get userApi => api.user;
  static CommunityApi get communityApi => api.community;

  /// Creates a match-scoped WebSocket service.
  /// The caller is responsible for disposing it.
  static MatchLiveService matchLive({
    required String matchId,
    String? baseUrl,
  }) {
    return MatchLiveService(
      matchId: matchId,
      baseUrl: baseUrl ?? AppConfig.wsBaseUrl,
    );
  }
}
