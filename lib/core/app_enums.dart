import 'package:flutter/material.dart';

import 'app_strings.dart';

/// Business enums used for type-safe logic instead of Chinese string matching.

/// Top-level stream categories shown in the home tabs.
enum StreamCategory {
  schedule,
  recommend,
  host,
  football,
  basketball,
  esports,
  blockchain,
}

extension StreamCategoryX on StreamCategory {
  String get label {
    switch (this) {
      case StreamCategory.schedule:
        return AppStrings.schedule;
      case StreamCategory.recommend:
        return AppStrings.recommend;
      case StreamCategory.host:
        return AppStrings.host;
      case StreamCategory.football:
        return AppStrings.football;
      case StreamCategory.basketball:
        return AppStrings.basketball;
      case StreamCategory.esports:
        return AppStrings.esports;
      case StreamCategory.blockchain:
        return AppStrings.blockchain;
    }
  }
}

/// Sport type used by schedule / upcoming / live match cards.
enum SportType {
  football,
  basketball,
  esports,
}

extension SportTypeX on SportType {
  String get label {
    switch (this) {
      case SportType.football:
        return AppStrings.football;
      case SportType.basketball:
        return AppStrings.basketball;
      case SportType.esports:
        return AppStrings.esports;
    }
  }

  static SportType fromStreamCategory(StreamCategory category) {
    switch (category) {
      case StreamCategory.basketball:
        return SportType.basketball;
      case StreamCategory.esports:
        return SportType.esports;
      case StreamCategory.football:
      case StreamCategory.recommend:
      case StreamCategory.schedule:
      case StreamCategory.host:
      case StreamCategory.blockchain:
        return SportType.football;
    }
  }
}

/// Banner badge category.
enum BadgeType {
  worldCup,
  esports,
  welfare,
  live,
  generic,
}

extension BadgeTypeX on BadgeType {
  static BadgeType fromBadge(String badge) {
    final b = badge.toLowerCase();
    if (b.contains('世界杯') || b.contains('赛事')) return BadgeType.worldCup;
    if (b.contains('电竞')) return BadgeType.esports;
    if (b.contains('福利') || b.contains('任务')) return BadgeType.welfare;
    if (b.contains('直播')) return BadgeType.live;
    return BadgeType.generic;
  }

  IconData get icon {
    switch (this) {
      case BadgeType.worldCup:
        return Icons.emoji_events_rounded;
      case BadgeType.esports:
        return Icons.sports_esports_rounded;
      case BadgeType.welfare:
        return Icons.card_giftcard_rounded;
      case BadgeType.live:
        return Icons.sensors_rounded;
      case BadgeType.generic:
        return Icons.campaign_rounded;
    }
  }

  String get cta {
    switch (this) {
      case BadgeType.worldCup:
        return AppStrings.watchNow;
      case BadgeType.esports:
        return AppStrings.enterZone;
      case BadgeType.welfare:
        return AppStrings.claimWelfare;
      case BadgeType.live:
        return AppStrings.watchLive;
      case BadgeType.generic:
        return AppStrings.viewDetails;
    }
  }
}

/// League filter used on the matches page.
enum LeagueFilter {
  all,
  worldCup,
  nba,
  esports,
  ufc,
}

extension LeagueFilterX on LeagueFilter {
  String get label {
    switch (this) {
      case LeagueFilter.all:
        return AppStrings.all;
      case LeagueFilter.worldCup:
        return AppStrings.worldCup;
      case LeagueFilter.nba:
        return AppStrings.nba;
      case LeagueFilter.esports:
        return AppStrings.esports;
      case LeagueFilter.ufc:
        return AppStrings.ufc;
    }
  }

  static LeagueFilter fromLabel(String label) {
    switch (label) {
      case AppStrings.worldCup:
        return LeagueFilter.worldCup;
      case AppStrings.nba:
        return LeagueFilter.nba;
      case AppStrings.esports:
        return LeagueFilter.esports;
      case AppStrings.ufc:
        return LeagueFilter.ufc;
      case AppStrings.all:
      default:
        return LeagueFilter.all;
    }
  }
}
