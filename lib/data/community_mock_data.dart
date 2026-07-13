import 'package:flutter/material.dart';
import '../models/community_post.dart';

class CommunityMockData {
  static const List<String> filters = [
    '热门',
    '世界杯',
    '足球',
    '篮球',
    '电竞',
  ];

  static final List<CommunityPost> posts = [
    CommunityPost(
      id: 'c1',
      tag: '世界杯',
      tagColor: const Color(0xFF3B82F6),
      title: '西班牙本届大赛状态火热，沙特能否再爆冷？',
      summary:
          '西班牙连续三场零封对手，控球率高达 67%。沙特反击犀利，但面对高位逼抢能否顶住压力？来聊聊你的比分预测。',
      author: '足坛观察员',
      authorColor: const Color(0xFF3B82F6),
      publishTime: '2小时前',
      viewCount: 23400,
      likeCount: 2300,
      commentCount: 128,
      isHot: true,
      matchHint: '西班牙 vs 沙特阿拉伯',
      replies: [
        const CommunityReply(
          id: 'r1-1',
          author: '斗牛士死忠',
          authorColor: Color(0xFFEF4444),
          content: '看好西班牙 2:0，亚马尔状态太好了。',
          time: '1小时前',
          likeCount: 89,
          isTop: true,
        ),
        const CommunityReply(
          id: 'r1-2',
          author: '亚洲足球粉',
          authorColor: Color(0xFF10B981),
          content: '沙特防反有机会，0:0 或 1:1 不是没可能。',
          time: '50分钟前',
          likeCount: 56,
        ),
        const CommunityReply(
          id: 'r1-3',
          author: '路人甲',
          authorColor: Color(0xFFF59E0B),
          content: '这场比赛直播哪里看？求指路。',
          time: '30分钟前',
          likeCount: 12,
        ),
      ],
    ),
    CommunityPost(
      id: 'c2',
      tag: '电竞',
      tagColor: const Color(0xFFE11D48),
      title: 'T1 决赛夜，你更看好谁？投票走起',
      summary:
          'Faker 再次带队闯入决赛，对手是状态同样火热的 BLG。中单对位或成关键，评论区留下你的冠军预测。',
      author: '峡谷先锋',
      authorColor: const Color(0xFF8B5CF6),
      publishTime: '4小时前',
      viewCount: 18200,
      likeCount: 1100,
      commentCount: 89,
      isHot: true,
      matchHint: 'T1 vs BLG',
      replies: [
        const CommunityReply(
          id: 'r2-1',
          author: '李哥十年粉',
          authorColor: Color(0xFF3B82F6),
          content: '五冠王来了，T1 3:1 带走。',
          time: '3小时前',
          likeCount: 210,
          isTop: true,
        ),
        const CommunityReply(
          id: 'r2-2',
          author: 'BLG加油',
          authorColor: Color(0xFFEC4899),
          content: '全华班冲一次，3:2 拿下！',
          time: '2小时前',
          likeCount: 178,
        ),
      ],
    ),
    CommunityPost(
      id: 'c3',
      tag: '足球',
      tagColor: const Color(0xFF22C55E),
      title: '本周五大联赛十佳球，你的第一名是？',
      summary:
          '英超远射、西甲倒钩、意甲凌空抽射轮番上演，选出你心中的本周最佳进球。',
      author: '进球集锦',
      authorColor: const Color(0xFFF97316),
      publishTime: '6小时前',
      viewCount: 15600,
      likeCount: 980,
      commentCount: 56,
      matchHint: '五大联赛',
      replies: [
        const CommunityReply(
          id: 'r3-1',
          author: '凌空爱好者',
          authorColor: Color(0xFF06B6D4),
          content: ' must be 那脚倒钩，教科书级别。',
          time: '5小时前',
          likeCount: 45,
        ),
        const CommunityReply(
          id: 'r3-2',
          author: '英超老球迷',
          authorColor: Color(0xFF6366F1),
          content: '萨拉赫那脚弧线球才是第一。',
          time: '4小时前',
          likeCount: 38,
        ),
      ],
    ),
    CommunityPost(
      id: 'c4',
      tag: '篮球',
      tagColor: const Color(0xFFEA580C),
      title: '湖人客场挑战勇士，紫金军团能否取胜',
      summary:
          '詹姆斯与库里再度对决，浓眉出战成疑。勇士主场战绩出色，湖人需要找回三分手感。',
      author: 'NBA夜猫子',
      authorColor: const Color(0xFF552583),
      publishTime: '8小时前',
      viewCount: 12100,
      likeCount: 760,
      commentCount: 201,
      isHot: true,
      matchHint: '湖人 vs 勇士',
      replies: [
        const CommunityReply(
          id: 'r4-1',
          author: '库里三分雨',
          authorColor: Color(0xFFFFC107),
          content: '勇士主场，湖人不稳，看好勇士赢 8 分。',
          time: '7小时前',
          likeCount: 102,
          isTop: true,
        ),
        const CommunityReply(
          id: 'r4-2',
          author: '詹密老王',
          authorColor: Color(0xFF552583),
          content: '浓眉不上的话内线要被打穿。',
          time: '6小时前',
          likeCount: 67,
        ),
      ],
    ),
    CommunityPost(
      id: 'c5',
      tag: '世界杯',
      tagColor: const Color(0xFF3B82F6),
      title: '阿根廷淘汰赛首发预测，梅西会轮休吗？',
      summary:
          '小组赛末轮已提前出线，斯卡洛尼大概率轮换部分主力。你觉得梅西是否应该首发找状态？',
      author: '蓝白守望',
      authorColor: const Color(0xFF38BDF8),
      publishTime: '10小时前',
      viewCount: 9800,
      likeCount: 540,
      commentCount: 73,
      matchHint: '阿根廷 vs 奥地利',
      replies: [
        const CommunityReply(
          id: 'r5-1',
          author: '梅球王粉',
          authorColor: Color(0xFF0EA5E9),
          content: '建议休息 60 分钟再上场，淘汰赛才是重点。',
          time: '9小时前',
          likeCount: 88,
        ),
      ],
    ),
    CommunityPost(
      id: 'c6',
      tag: '足球',
      tagColor: const Color(0xFF22C55E),
      title: '法国防线频频失误，淘汰赛能走多远？',
      summary:
          '三场比赛丢了 4 球，德尚的中卫组合备受质疑。面对伊拉克的反击，法国需要解决防空问题。',
      author: '法鸡观察',
      authorColor: const Color(0xFF002395),
      publishTime: '12小时前',
      viewCount: 8500,
      likeCount: 430,
      commentCount: 61,
      matchHint: '法国 vs 伊拉克',
      replies: [
        const CommunityReply(
          id: 'r6-1',
          author: '高卢雄鸡',
          authorColor: Color(0xFF60A5FA),
          content: '中场控制力下降是根源，坎特不上影响太大。',
          time: '11小时前',
          likeCount: 55,
        ),
      ],
    ),
  ];

  static List<CommunityPost> byFilter(String filter) {
    if (filter == '热门') {
      return posts.where((p) => p.isHot).toList();
    }
    if (filter == '全部') return posts;
    return posts.where((p) => p.tag == filter || p.title.contains(filter)).toList();
  }
}
