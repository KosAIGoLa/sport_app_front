import 'dart:async';

import '../../models/match_live_update.dart';
import 'websocket_service.dart';

/// WebSocket service scoped to a single match.
///
/// Broadcasts typed live updates (score, events, stats, lineups) that can be
/// consumed by [MatchDetailPage].
class MatchLiveService {
  MatchLiveService({required this.matchId, required this.baseUrl})
    : _ws = WebSocketService(url: '$baseUrl/match/$matchId');

  final String matchId;
  final String baseUrl;

  final WebSocketService _ws;

  final _updateController = StreamController<MatchLiveUpdate>.broadcast();
  final _scoreController = StreamController<MatchScoreUpdate>.broadcast();
  final _eventsController = StreamController<MatchLiveEvent>.broadcast();
  final _statsController = StreamController<List<MatchLiveStat>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<MatchLiveUpdate> get updates => _updateController.stream;
  Stream<MatchScoreUpdate> get scoreUpdates => _scoreController.stream;
  Stream<MatchLiveEvent> get events => _eventsController.stream;
  Stream<List<MatchLiveStat>> get stats => _statsController.stream;
  Stream<bool> get connectionChanges => _connectionController.stream;

  bool get isConnected => _ws.isConnected;

  /// Connect to the match WebSocket and subscribe to live channels.
  void connect() {
    _ws.connectionChanges.listen(_connectionController.add);
    _ws.messages.listen(_onMessage);
    _ws.connect();
    _ws.send({
      'action': 'subscribe',
      'matchId': matchId,
      'channels': ['score', 'events', 'stats', 'period', 'lineups'],
    });
  }

  void _onMessage(Map<String, dynamic> payload) {
    final update = MatchLiveUpdate.fromJson(payload);
    if (update.matchId != matchId && update.matchId.isNotEmpty) return;

    _updateController.add(update);

    switch (update.type) {
      case MatchUpdateType.score:
        if (update.score != null) _scoreController.add(update.score!);
      case MatchUpdateType.event:
        if (update.event != null) _eventsController.add(update.event!);
      case MatchUpdateType.stats:
        if (update.stats.isNotEmpty) _statsController.add(update.stats);
      case MatchUpdateType.period:
      case MatchUpdateType.lineups:
      case MatchUpdateType.heartbeat:
      case MatchUpdateType.unknown:
        break;
    }
  }

  /// Send a plain text chat/comment message (if backend supports it).
  void sendComment(String text) {
    _ws.send({'action': 'comment', 'matchId': matchId, 'text': text});
  }

  /// Close the connection and release all resources.
  void dispose() {
    _ws.dispose();
    _updateController.close();
    _scoreController.close();
    _eventsController.close();
    _statsController.close();
    _connectionController.close();
  }
}
