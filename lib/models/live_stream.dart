import 'package:flutter/material.dart';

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
        return '赛程';
      case StreamCategory.recommend:
        return '推荐';
      case StreamCategory.host:
        return '主播';
      case StreamCategory.football:
        return '足球';
      case StreamCategory.basketball:
        return '篮球';
      case StreamCategory.esports:
        return '电竞';
      case StreamCategory.blockchain:
        return '区块链';
    }
  }
}

class LiveStream {
  const LiveStream({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.hostName,
    required this.viewers,
    required this.category,
    required this.chipLabel,
    required this.thumbnailColors,
    required this.homeTeam,
    required this.awayTeam,
    this.tag,
    this.isLive = true,
    /// HTTP-FLV live URL (optional).
    this.flvUrl,
    /// HLS / m3u8 live URL, may be AES-encrypted (optional).
    this.hlsUrl,
    /// Extra HTTP headers for anti-leech / token auth.
    this.playHeaders = const {},
  });

  final String id;
  final String title;
  final String subtitle;
  final String hostName;
  final int viewers;
  final StreamCategory category;
  final String chipLabel;
  final List<Color> thumbnailColors;
  final String homeTeam;
  final String awayTeam;
  final String? tag;
  final bool isLive;
  final String? flvUrl;
  final String? hlsUrl;
  final Map<String, String> playHeaders;

  /// Safe primary thumbnail color (never throws on empty list).
  static const Color fallbackColor0 = Color(0xFF1B5E20);
  static const Color fallbackColor1 = Color(0xFF0D47A1);

  Color get color0 =>
      thumbnailColors.isNotEmpty ? thumbnailColors[0] : fallbackColor0;

  Color get color1 => thumbnailColors.length > 1
      ? thumbnailColors[1]
      : (thumbnailColors.isNotEmpty ? thumbnailColors[0] : fallbackColor1);

  String get viewersLabel {
    if (viewers >= 10000) {
      final w = viewers / 10000;
      return w == w.roundToDouble()
          ? '${w.toStringAsFixed(0)}.0w'
          : '${w.toStringAsFixed(2)}w'.replaceAll(RegExp(r'0+w$'), 'w').replaceAll(RegExp(r'\.0+w$'), '.0w');
    }
    return '$viewers';
  }

  /// Friendly display: 1.06w style when >= 10000
  String get heatLabel {
    if (viewers >= 10000) {
      return '${(viewers / 10000).toStringAsFixed(2)}w';
    }
    return '$viewers';
  }
}
