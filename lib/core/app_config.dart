/// Central app configuration.
///
/// Put all environment-specific values here (base URLs, keys, timeouts)
/// so they are easy to switch between dev / staging / prod.
class AppConfig {
  AppConfig._();

  /// REST API base URL.
  static String apiBaseUrl = 'https://api.example.com';

  /// WebSocket base URL.
  static String wsBaseUrl = 'wss://live.example.com/ws';

  /// Default API timeout.
  static const Duration apiTimeout = Duration(seconds: 30);

  /// WebSocket reconnect interval.
  static const Duration wsReconnectInterval = Duration(seconds: 3);
}
