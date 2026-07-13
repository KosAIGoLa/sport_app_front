import 'package:flutter/material.dart';

/// 社区讨论帖模型
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.summary,
    required this.author,
    required this.authorColor,
    required this.publishTime,
    required this.viewCount,
    required this.likeCount,
    required this.commentCount,
    required this.replies,
    this.matchHint,
    this.isHot = false,
  });

  final String id;
  final String tag;
  final Color tagColor;
  final String title;
  final String summary;
  final String author;
  final Color authorColor;
  final String publishTime;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final String? matchHint;
  final bool isHot;
  final List<CommunityReply> replies;
}

/// 社区回复/评论模型
class CommunityReply {
  const CommunityReply({
    required this.id,
    required this.author,
    required this.authorColor,
    required this.content,
    required this.time,
    required this.likeCount,
    this.isTop = false,
  });

  final String id;
  final String author;
  final Color authorColor;
  final String content;
  final String time;
  final int likeCount;
  final bool isTop;
}
