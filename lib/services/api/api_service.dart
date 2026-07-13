import 'core/api_client.dart';
import 'features/auth_api.dart';
import 'features/community_api.dart';
import 'features/live_api.dart';
import 'features/match_api.dart';
import 'features/user_api.dart';

/// Injectable API facade.
///
/// Holds an [ApiClient] instance and exposes feature-scoped API helpers:
/// [auth], [live], [match], [user], [community].
///
/// This class is instance-based so you can inject a mock [ApiClient] in tests:
/// ```dart
/// final mockClient = MockApiClient();
/// final api = ApiService(client: mockClient);
/// final resp = await api.match.getDetail('match_1');
/// ```
///
/// New business modules should add a new `*Api` class and expose it here.
class ApiService {
  ApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  late final AuthApi auth = AuthApi(_client);
  late final LiveApi live = LiveApi(_client);
  late final MatchApi match = MatchApi(_client);
  late final UserApi user = UserApi(_client);
  late final CommunityApi community = CommunityApi(_client);

  ApiClient get client => _client;

  void setAuthToken(String? token) {
    _client.setAuthToken(token);
  }

  void dispose() {
    _client.dispose();
  }
}
