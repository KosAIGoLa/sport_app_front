import '../../../core/app_config.dart';

/// API endpoint constants.
///
/// Set [AppConfig.apiBaseUrl] once at app startup; all endpoints derive from it.
class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => AppConfig.apiBaseUrl;
  static String get baseUrlV1 => '$baseUrl/v1';

  // Auth
  static String login = '$baseUrlV1/auth/login';
  static String register = '$baseUrlV1/auth/register';
  static String refreshToken = '$baseUrlV1/auth/refresh';
  static String logout = '$baseUrlV1/auth/logout';

  // Live
  static String liveStreams = '$baseUrlV1/live/streams';
  static String liveStreamDetail(String id) => '$baseUrlV1/live/streams/$id';
  static String liveCategories = '$baseUrlV1/live/categories';
  static String liveHosts = '$baseUrlV1/live/hosts';

  // Match / Schedule
  static String matches = '$baseUrlV1/matches';
  static String matchDetail(String id) => '$baseUrlV1/matches/$id';
  static String matchEvents(String id) => '$baseUrlV1/matches/$id/events';
  static String matchStats(String id) => '$baseUrlV1/matches/$id/stats';
  static String matchLineup(String id) => '$baseUrlV1/matches/$id/lineup';
  static String matchLiveStreams(String id) =>
      '$baseUrlV1/matches/$id/live-streams';
  static String schedule = '$baseUrlV1/schedule';
  static String standings = '$baseUrlV1/standings';

  // User / Profile
  static String userProfile = '$baseUrlV1/users/me';
  static String userHistory = '$baseUrlV1/users/me/history';
  static String userFavorites = '$baseUrlV1/users/me/favorites';
  static String userFollowing = '$baseUrlV1/users/me/following';
  static String userFollowers = '$baseUrlV1/users/me/followers';
  static String userTasks = '$baseUrlV1/users/me/tasks';
  static String userWallet = '$baseUrlV1/users/me/wallet';
  static String userGifts = '$baseUrlV1/users/me/gifts';
  static String userBets = '$baseUrlV1/users/me/bets';

  // Community
  static String posts = '$baseUrlV1/community/posts';
  static String postDetail(String id) => '$baseUrlV1/community/posts/$id';
  static String postComments(String id) =>
      '$baseUrlV1/community/posts/$id/comments';

  // Notifications
  static String notifications = '$baseUrlV1/notifications';
  static String markNotificationsRead = '$baseUrlV1/notifications/read';

  // Search
  static String search = '$baseUrlV1/search';
}
