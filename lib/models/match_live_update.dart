import 'package:flutter/material.dart';

/// Live update types pushed from the match WebSocket.
enum MatchUpdateType {
  score,
  event,
  stats,
  period,
  lineups,
  heartbeat,
  unknown,
}

/// Event types for in-match incidents.
enum MatchIncidentType {
  goal,
  penalty,
  substitution,
  redCard,
  yellowCard,
  corner,
  secondYellow,
  injury,
  kickoff,
  ownGoal,
  other;

  static MatchIncidentType fromString(String? value) {
    switch (value) {
      case 'goal':
        return MatchIncidentType.goal;
      case 'penalty':
        return MatchIncidentType.penalty;
      case 'substitution':
        return MatchIncidentType.substitution;
      case 'redCard':
        return MatchIncidentType.redCard;
      case 'yellowCard':
        return MatchIncidentType.yellowCard;
      case 'corner':
        return MatchIncidentType.corner;
      case 'secondYellow':
        return MatchIncidentType.secondYellow;
      case 'injury':
        return MatchIncidentType.injury;
      case 'kickoff':
        return MatchIncidentType.kickoff;
      case 'ownGoal':
        return MatchIncidentType.ownGoal;
      default:
        return MatchIncidentType.other;
    }
  }
}

/// A single live event such as a goal, card, or substitution.
class MatchLiveEvent {
  const MatchLiveEvent({
    required this.id,
    required this.time,
    required this.text,
    required this.type,
    this.home = true,
  });

  final String id;
  final String time;
  final String text;
  final MatchIncidentType type;
  final bool home;

  IconData get icon {
    switch (type) {
      case MatchIncidentType.goal:
      case MatchIncidentType.penalty:
      case MatchIncidentType.ownGoal:
        return Icons.sports_soccer;
      case MatchIncidentType.substitution:
        return Icons.swap_horiz;
      case MatchIncidentType.redCard:
        return Icons.square;
      case MatchIncidentType.yellowCard:
        return Icons.square;
      case MatchIncidentType.corner:
        return Icons.flag;
      case MatchIncidentType.secondYellow:
        return Icons.square;
      case MatchIncidentType.injury:
        return Icons.add_circle;
      case MatchIncidentType.kickoff:
        return Icons.sports;
      case MatchIncidentType.other:
        return Icons.circle;
    }
  }

  Color get color {
    switch (type) {
      case MatchIncidentType.redCard:
      case MatchIncidentType.injury:
        return Colors.red;
      case MatchIncidentType.yellowCard:
        return const Color(0xFFFFB300);
      case MatchIncidentType.secondYellow:
        return const Color(0xFFFF9800);
      case MatchIncidentType.goal:
      case MatchIncidentType.penalty:
      case MatchIncidentType.ownGoal:
      case MatchIncidentType.substitution:
      case MatchIncidentType.corner:
      case MatchIncidentType.kickoff:
      case MatchIncidentType.other:
        return Colors.black87;
    }
  }
}

/// A live stats update for one metric (e.g., possession, shots).
class MatchLiveStat {
  const MatchLiveStat({
    required this.label,
    required this.homeValue,
    required this.awayValue,
  });

  final String label;
  final String homeValue;
  final String awayValue;
}

/// Score update broadcast.
class MatchScoreUpdate {
  const MatchScoreUpdate({
    required this.homeScore,
    required this.awayScore,
    required this.matchTime,
    required this.period,
  });

  final int homeScore;
  final int awayScore;
  final String matchTime;
  final String period;
}

/// Parsed match live update from the WebSocket.
class MatchLiveUpdate {
  const MatchLiveUpdate({
    required this.type,
    required this.matchId,
    required this.timestamp,
    this.score,
    this.event,
    this.stats = const [],
    this.period,
    this.lineupHome,
    this.lineupAway,
  });

  final MatchUpdateType type;
  final String matchId;
  final DateTime timestamp;
  final MatchScoreUpdate? score;
  final MatchLiveEvent? event;
  final List<MatchLiveStat> stats;
  final String? period;
  final Map<String, dynamic>? lineupHome;
  final Map<String, dynamic>? lineupAway;

  factory MatchLiveUpdate.fromJson(Map<String, dynamic> json) {
    final typeString = json['type'] as String? ?? 'unknown';
    final type = MatchUpdateType.values.firstWhere(
      (e) => e.name == typeString,
      orElse: () => MatchUpdateType.unknown,
    );

    return MatchLiveUpdate(
      type: type,
      matchId: json['matchId'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      score: json['score'] != null
          ? MatchScoreUpdate(
              homeScore: (json['score']['home'] as num?)?.toInt() ?? 0,
              awayScore: (json['score']['away'] as num?)?.toInt() ?? 0,
              matchTime: json['score']['time'] as String? ?? '',
              period: json['score']['period'] as String? ?? '',
            )
          : null,
      event: json['event'] != null
          ? MatchLiveEvent(
              id: json['event']['id'] as String? ?? '',
              time: json['event']['time'] as String? ?? '',
              text: json['event']['text'] as String? ?? '',
              type: MatchIncidentType.fromString(
                json['event']['type'] as String?,
              ),
              home: json['event']['home'] as bool? ?? true,
            )
          : null,
      stats:
          (json['stats'] as List<dynamic>?)
              ?.map(
                (e) => MatchLiveStat(
                  label: e['label'] as String? ?? '',
                  homeValue: e['home'].toString(),
                  awayValue: e['away'].toString(),
                ),
              )
              .toList() ??
          const [],
      period: json['period'] as String?,
      lineupHome: json['lineupHome'] as Map<String, dynamic>?,
      lineupAway: json['lineupAway'] as Map<String, dynamic>?,
    );
  }
}
