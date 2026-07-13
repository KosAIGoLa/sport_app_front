import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../models/live_stream.dart';

class MockData {
  static const categories = StreamCategory.values;

  static const filterChips = [
    '全部',
    '2026年世界杯小组赛E组',
    '2026年世界杯小组赛F组',
    '足球精彩瞬间',
    '足球',
    '2022世界杯1/8决赛',
  ];

  static final List<LiveStream> streams = [
    LiveStream(
      id: '1',
      title: '西班牙vs沙特阿拉伯',
      subtitle: '2026年世界杯小组赛H组',
      hostName: '黑马逆袭',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛E组',
      thumbnailColors: [const Color(0xFFC60B1E), const Color(0xFF006C35)],
      homeTeam: '西班牙',
      awayTeam: '沙特',
      tag: '世界杯',
    ),
    LiveStream(
      id: '2',
      title: '比利时vs伊朗',
      subtitle: '2026年世界杯小组赛G组',
      hostName: '决胜时刻',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛F组',
      thumbnailColors: [const Color(0xFFFDDA25), const Color(0xFF239F40)],
      homeTeam: '比利时',
      awayTeam: '伊朗',
      tag: '世界杯',
    ),
    LiveStream(
      id: '3',
      title: '乌拉圭vs佛得角',
      subtitle: '2026年世界杯小组赛H组',
      hostName: '全场沸腾',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛E组',
      thumbnailColors: [const Color(0xFF0038A8), const Color(0xFF003893)],
      homeTeam: '乌拉圭',
      awayTeam: '佛得角',
      tag: '世界杯',
    ),
    LiveStream(
      id: '4',
      title: '新西兰vs埃及',
      subtitle: '2026年世界杯小组赛G组',
      hostName: '一封封神',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛F组',
      thumbnailColors: [const Color(0xFF000000), const Color(0xFFCE1126)],
      homeTeam: '新西兰',
      awayTeam: '埃及',
      tag: '世界杯',
    ),
    LiveStream(
      id: '5',
      title: '挪威vs塞内加尔',
      subtitle: '2026年世界杯小组赛I组',
      hostName: '战神附体',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛E组',
      thumbnailColors: [const Color(0xFFBA0C2F), const Color(0xFF00853F)],
      homeTeam: '挪威',
      awayTeam: '塞内加尔',
      tag: '世界杯',
    ),
    LiveStream(
      id: '6',
      title: '约旦vs阿尔及利亚',
      subtitle: '2026年世界杯小组赛J组',
      hostName: '天秀瞬间',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛F组',
      thumbnailColors: [const Color(0xFF007A3D), const Color(0xFF006233)],
      homeTeam: '约旦',
      awayTeam: '阿尔及利亚',
      tag: '世界杯',
    ),
    LiveStream(
      id: '7',
      title: '阿根廷vs奥地利',
      subtitle: '2026年世界杯小组赛J组',
      hostName: '经典重播',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛E组',
      thumbnailColors: [const Color(0xFF74ACDF), const Color(0xFFED2939)],
      homeTeam: '阿根廷',
      awayTeam: '奥地利',
      tag: '世界杯',
    ),
    LiveStream(
      id: '8',
      title: '法国vs伊拉克',
      subtitle: '2026年世界杯小组赛',
      hostName: '名场集锦',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2026年世界杯小组赛F组',
      thumbnailColors: [const Color(0xFF002395), const Color(0xFFCE1126)],
      homeTeam: '法国',
      awayTeam: '伊拉克',
      tag: '世界杯',
    ),
    // Recommend / mixed content
    LiveStream(
      id: '9',
      title: '最惨烈的25次受伤',
      subtitle: '足球',
      hostName: '小九卫星160',
      viewers: 12600,
      category: StreamCategory.recommend,
      chipLabel: '足球精彩瞬间',
      thumbnailColors: [const Color(0xFF1A4D8F), const Color(0xFFE85D04)],
      homeTeam: '足球',
      awayTeam: '集锦',
      tag: '精彩',
    ),
    LiveStream(
      id: '10',
      title: 'Boogey猎奇集锦',
      subtitle: 'WWE',
      hostName: '小九卫星2',
      viewers: 13800,
      category: StreamCategory.recommend,
      chipLabel: '足球',
      thumbnailColors: [const Color(0xFF1A1A2E), const Color(0xFFE94560)],
      homeTeam: 'WWE',
      awayTeam: 'TOP25',
      tag: '摔角',
    ),
    LiveStream(
      id: '11',
      title: '小鹰vs康纳',
      subtitle: 'UFC',
      hostName: '小九卫星11',
      viewers: 10700,
      category: StreamCategory.recommend,
      chipLabel: '足球精彩瞬间',
      thumbnailColors: [const Color(0xFF0D1B2A), const Color(0xFFD00000)],
      homeTeam: '小鹰',
      awayTeam: '康纳',
      tag: 'UFC',
    ),
    LiveStream(
      id: '12',
      title: '血染战场不要命了！',
      subtitle: 'WWE',
      hostName: '小9直播1',
      viewers: 10600,
      category: StreamCategory.recommend,
      chipLabel: '足球',
      thumbnailColors: [const Color(0xFF2D0A0A), const Color(0xFF9B2226)],
      homeTeam: '血染',
      awayTeam: '战场',
      tag: 'WWE',
    ),
    LiveStream(
      id: '13',
      title: '十大恐怖时刻',
      subtitle: 'WWE',
      hostName: '阿巴直播1',
      viewers: 11000,
      category: StreamCategory.recommend,
      chipLabel: '足球精彩瞬间',
      thumbnailColors: [const Color(0xFF000000), const Color(0xFF8B0000)],
      homeTeam: '恐怖',
      awayTeam: '时刻',
      tag: 'WWE',
    ),
    LiveStream(
      id: '14',
      title: '一把剪子妄想撬开头骨？',
      subtitle: 'WWE',
      hostName: '阿巴直播',
      viewers: 11200,
      category: StreamCategory.recommend,
      chipLabel: '足球',
      thumbnailColors: [const Color(0xFF1B1B2F), const Color(0xFFE63946)],
      homeTeam: '疯狂',
      awayTeam: '对决',
      tag: 'WWE',
    ),
    LiveStream(
      id: '15',
      title: '顶级疯狂时刻',
      subtitle: 'MMA',
      hostName: '阿巴直播',
      viewers: 10100,
      category: StreamCategory.recommend,
      chipLabel: '足球精彩瞬间',
      thumbnailColors: [const Color(0xFF14213D), const Color(0xFFFCA311)],
      homeTeam: 'MMA',
      awayTeam: '巅峰',
      tag: 'MMA',
    ),
    // Esports
    LiveStream(
      id: '16',
      title: '哥斯达黎加VS德国',
      subtitle: '2022世界杯小组赛E组',
      hostName: '小9直播3',
      viewers: 11600,
      category: StreamCategory.esports,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF002B7F), const Color(0xFF000000)],
      homeTeam: '哥斯达黎加',
      awayTeam: '德国',
      tag: '世界杯',
    ),
    LiveStream(
      id: '17',
      title: '法国VS波兰',
      subtitle: '2022世界杯1/8决赛',
      hostName: '小9直播',
      viewers: 12500,
      category: StreamCategory.esports,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF002395), const Color(0xFFDC143C)],
      homeTeam: '法国',
      awayTeam: '波兰',
      tag: '世界杯',
    ),
    LiveStream(
      id: '18',
      title: '摩洛哥VS葡萄牙',
      subtitle: '2022世界杯1/4决赛',
      hostName: '热血曼联',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFFC1272D), const Color(0xFF006600)],
      homeTeam: '摩洛哥',
      awayTeam: '葡萄牙',
      tag: '世界杯',
    ),
    LiveStream(
      id: '19',
      title: '法国VS摩洛哥',
      subtitle: '2022世界杯半决赛',
      hostName: '小9直播153',
      viewers: 10000,
      category: StreamCategory.football,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF002395), const Color(0xFFC1272D)],
      homeTeam: '法国',
      awayTeam: '摩洛哥',
      tag: '世界杯',
    ),
    LiveStream(
      id: '20',
      title: '克罗地亚VS摩洛哥',
      subtitle: '2022世界杯季军赛',
      hostName: '小9直播160',
      viewers: 11200,
      category: StreamCategory.football,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF171796), const Color(0xFFC1272D)],
      homeTeam: '克罗地亚',
      awayTeam: '摩洛哥',
      tag: '世界杯',
    ),
    LiveStream(
      id: '21',
      title: 'KTvsT1',
      subtitle: '2025全球总决赛',
      hostName: '小九卫星165',
      viewers: 12600,
      category: StreamCategory.esports,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF0A0A2A), const Color(0xFFE0AA3E)],
      homeTeam: 'KT',
      awayTeam: 'T1',
      tag: '电竞',
    ),
    LiveStream(
      id: '22',
      title: '最终BOSS战',
      subtitle: '黑神话悟空',
      hostName: '阿巴直播',
      viewers: 10600,
      category: StreamCategory.esports,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF1A0A00), const Color(0xFF8B4513)],
      homeTeam: '悟空',
      awayTeam: 'BOSS',
      tag: '游戏',
    ),
    LiveStream(
      id: '23',
      title: 'SpiritvsFaZe',
      subtitle: 'csgo总决赛',
      hostName: '小9直播152',
      viewers: 10000,
      category: StreamCategory.esports,
      chipLabel: '2022世界杯1/8决赛',
      thumbnailColors: [const Color(0xFF0D1B2A), const Color(0xFFE63946)],
      homeTeam: 'Spirit',
      awayTeam: 'FaZe',
      tag: 'CSGO',
    ),
    LiveStream(
      id: '24',
      title: '湖人vs勇士',
      subtitle: 'NBA常规赛',
      hostName: '篮球火神',
      viewers: 15200,
      category: StreamCategory.basketball,
      chipLabel: '全部',
      thumbnailColors: [const Color(0xFF552583), const Color(0xFF1D428A)],
      homeTeam: '湖人',
      awayTeam: '勇士',
      tag: 'NBA',
    ),
    LiveStream(
      id: '25',
      title: '凯尔特人vs热火',
      subtitle: 'NBA东部决赛',
      hostName: '绿军解说',
      viewers: 18900,
      category: StreamCategory.basketball,
      chipLabel: '全部',
      thumbnailColors: [const Color(0xFF007A33), const Color(0xFF98002E)],
      homeTeam: '凯尔特人',
      awayTeam: '热火',
      tag: 'NBA',
    ),
  ];

  static List<LiveStream> byCategory(StreamCategory category) {
    if (category == StreamCategory.recommend) {
      return streams
          .where((s) =>
              s.category == StreamCategory.recommend ||
              s.category == StreamCategory.football ||
              s.category == StreamCategory.esports)
          .toList();
    }
    if (category == StreamCategory.schedule) {
      return streams
          .where((s) =>
              s.category == StreamCategory.football ||
              s.category == StreamCategory.basketball)
          .toList();
    }
    if (category == StreamCategory.host) {
      return List.of(streams)..shuffle();
    }
    return streams.where((s) => s.category == category).toList();
  }

  static List<LiveStream> byChip(String chip, List<LiveStream> source) {
    if (chip == AppStrings.all) return source;
    return source.where((s) => s.chipLabel == chip || s.subtitle.contains(chip) || s.tag == chip).toList();
  }

  /// 赛程页日期（img8/img9）
  static final scheduleDays = [
    ScheduleDay(id: 'today', label: '今天', subLabel: '', isToday: true),
    ScheduleDay(id: 'd1', label: '07/14', subLabel: '星期二'),
    ScheduleDay(id: 'd2', label: '07/15', subLabel: '星期三'),
    ScheduleDay(id: 'd3', label: '07/16', subLabel: '星期四'),
    ScheduleDay(id: 'd4', label: '07/17', subLabel: '星期五'),
    ScheduleDay(id: 'd5', label: '07/18', subLabel: '星期六'),
  ];

  /// 赛程比赛列表
  static final scheduleMatches = [
    ScheduleMatch(
      id: 'sm1',
      dayId: 'today',
      sport: SportType.football,
      time: '01:00',
      league: '厄瓜多尔甲级联赛',
      home: '基多大学体育',
      away: '利伯塔德洛哈',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFF1565C0),
      awayColor: Color(0xFFF9A825),
    ),
    ScheduleMatch(
      id: 'sm2',
      dayId: 'today',
      sport: SportType.football,
      time: '01:00',
      league: '阿根廷丙级曼特波里顿联赛',
      home: '祖文图德尤尼达',
      away: 'CA卢加诺',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFFC62828),
      awayColor: Color(0xFFE65100),
    ),
    ScheduleMatch(
      id: 'sm3',
      dayId: 'today',
      sport: SportType.football,
      time: '01:00',
      league: '摩尔多瓦超级联赛',
      home: '米尔沙米',
      away: '布尤卡尼',
      homeScore: 0,
      awayScore: 1,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFFC62828),
      awayColor: Color(0xFF1565C0),
    ),
    ScheduleMatch(
      id: 'sm4',
      dayId: 'today',
      sport: SportType.football,
      time: '01:10',
      league: '哥伦比亚地区联赛',
      home: 'CFD拉诺东方',
      away: '莫利诺维',
      homeScore: 0,
      awayScore: 3,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFF212121),
      awayColor: Color(0xFF0D47A1),
    ),
    ScheduleMatch(
      id: 'sm5',
      dayId: 'today',
      sport: SportType.football,
      time: '01:15',
      league: '挪威超级联赛',
      home: '萨普斯堡',
      away: '维京',
      homeScore: 1,
      awayScore: 0,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFF1565C0),
      awayColor: Color(0xFFB71C1C),
    ),
    ScheduleMatch(
      id: 'sm6',
      dayId: 'today',
      sport: SportType.football,
      time: '01:20',
      league: '罗马尼亚超级联赛',
      home: '克拉约瓦大学',
      away: '克卢日大学',
      homeScore: 1,
      awayScore: 1,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFF0D47A1),
      awayColor: Color(0xFF1B5E20),
    ),
    ScheduleMatch(
      id: 'sm7',
      dayId: 'today',
      sport: SportType.football,
      time: '01:30',
      league: '球会友谊赛',
      home: '普罗夫迪夫博特夫',
      away: '旧扎戈拉贝罗',
      homeScore: 3,
      awayScore: 0,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFFF9A825),
      awayColor: Color(0xFF2E7D32),
    ),
    ScheduleMatch(
      id: 'sm8',
      dayId: 'today',
      sport: SportType.football,
      time: '01:45',
      league: '巴西里约州乙级联赛B1',
      home: '卡多佐莫雷拉RJ',
      away: '布雷西亚巴拉',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFF6A1B9A),
      awayColor: Color(0xFF1565C0),
    ),
    ScheduleMatch(
      id: 'sm9',
      dayId: 'today',
      sport: SportType.football,
      time: '01:45',
      league: '巴西里约州乙级联赛B1',
      home: '布奥斯',
      away: '里约巴拉',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFF6A1B9A),
      awayColor: Color(0xFF0D47A1),
    ),
    ScheduleMatch(
      id: 'sm10',
      dayId: 'today',
      sport: SportType.football,
      time: '01:45',
      league: '巴西里约州乙级联赛B1',
      home: '巴拉曼萨',
      away: '苏扎',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFF1565C0),
      awayColor: Color(0xFF424242),
    ),
    // 篮球
    ScheduleMatch(
      id: 'sm11',
      dayId: 'today',
      sport: SportType.basketball,
      time: '10:30',
      league: 'NBA常规赛',
      home: '湖人',
      away: '勇士',
      homeScore: 98,
      awayScore: 102,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFF552583),
      awayColor: Color(0xFF1D428A),
    ),
    ScheduleMatch(
      id: 'sm12',
      dayId: 'today',
      sport: SportType.basketball,
      time: '11:00',
      league: 'NBA常规赛',
      home: '凯尔特人',
      away: '热火',
      homeScore: 88,
      awayScore: 85,
      status: ScheduleMatchStatus.inProgress,
      homeColor: Color(0xFF007A33),
      awayColor: Color(0xFF98002E),
    ),
    // 电竞
    ScheduleMatch(
      id: 'sm13',
      dayId: 'today',
      sport: SportType.esports,
      time: '18:00',
      league: '全球总决赛',
      home: 'T1',
      away: 'KT',
      homeScore: 2,
      awayScore: 1,
      status: ScheduleMatchStatus.live,
      homeColor: Color(0xFFE0AA3E),
      awayColor: Color(0xFFB71C1C),
    ),
    ScheduleMatch(
      id: 'sm14',
      dayId: 'today',
      sport: SportType.esports,
      time: '20:00',
      league: 'CSGO总决赛',
      home: 'Spirit',
      away: 'FaZe',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.upcoming,
      homeColor: Color(0xFF0D1B2A),
      awayColor: Color(0xFFE63946),
    ),
    // 其它日期示例
    ScheduleMatch(
      id: 'sm15',
      dayId: 'd1',
      sport: SportType.football,
      time: '03:00',
      league: '世界杯',
      home: '法国',
      away: '西班牙',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.upcoming,
      homeColor: Color(0xFF002395),
      awayColor: Color(0xFFC60B1E),
    ),
    ScheduleMatch(
      id: 'sm16',
      dayId: 'd2',
      sport: SportType.football,
      time: '03:00',
      league: '世界杯',
      home: '英格兰',
      away: '阿根廷',
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.upcoming,
      homeColor: Color(0xFFFFFFFF),
      awayColor: Color(0xFF74ACDF),
    ),
  ];

  static List<ScheduleMatch> scheduleBy({
    required String dayId,
    required SportType sport,
  }) {
    return scheduleMatches
        .where((m) => m.dayId == dayId && m.sport == sport)
        .toList();
  }

  /// Home recommend banners
  static final homeBanners = [
    HomeBanner(
      id: 'b1',
      title: '重新回归的家人们请知悉：',
      body:
          '如果您无法聊天或者看不到聊天界面，请访问网页版重新下载，最新短域名',
      domains: 'x9ply.co  x9kix.co  x9lvl.co',
      footer: '老客户回归可以找助理领取回归大礼包！',
      badge: '小9直播',
      colors: [const Color(0xFF9B2FF5), const Color(0xFF6B1FE8)],
    ),
    HomeBanner(
      id: 'b2',
      title: '2026 世界杯火热进行中',
      body: '精彩对决全场直播，名嘴解说实时互动，错过等一年！',
      domains: '立即进入直播专区观看',
      footer: '关注主播不错过任何进球瞬间',
      badge: '世界杯',
      colors: [const Color(0xFF1A73E8), const Color(0xFF0D47A1)],
    ),
    HomeBanner(
      id: 'b3',
      title: '每日任务领积分',
      body: '签到、看直播、发弹幕、分享均可获得积分奖励',
      domains: '积分可兑换金币与礼品',
      footer: '点击右下角「每日任务」立即参与',
      badge: '福利',
      colors: [const Color(0xFFFF2D78), const Color(0xFFB833F5)],
    ),
    HomeBanner(
      id: 'b4',
      title: '电竞总决赛本周开战',
      body: 'KT vs T1、Spirit vs FaZe 等焦点对决一网打尽',
      domains: '超清直播 · 弹幕互动',
      footer: '前往电竞专区锁定席位',
      badge: '电竞',
      colors: [const Color(0xFF0A0A2A), const Color(0xFFE0AA3E)],
    ),
  ];

  /// Upcoming matches for home reservation cards
  static final upcomingMatches = [
    UpcomingMatch(
      id: 'um1',
      league: '世界杯',
      home: '法国',
      away: '西班牙',
      homeFlag: '🇫🇷',
      awayFlag: '🇪🇸',
      date: '07-15',
      time: '03:00',
    ),
    UpcomingMatch(
      id: 'um2',
      league: '世界杯',
      home: '英格兰',
      away: '阿根廷',
      homeFlag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
      awayFlag: '🇦🇷',
      date: '07-16',
      time: '03:00',
    ),
    UpcomingMatch(
      id: 'um3',
      league: '世界杯',
      home: '巴西',
      away: '德国',
      homeFlag: '🇧🇷',
      awayFlag: '🇩🇪',
      date: '07-17',
      time: '06:00',
    ),
    UpcomingMatch(
      id: 'um4',
      league: 'NBA',
      home: '湖人',
      away: '勇士',
      homeFlag: '🏀',
      awayFlag: '🏀',
      date: '07-18',
      time: '10:30',
    ),
    UpcomingMatch(
      id: 'um5',
      league: '电竞',
      home: 'T1',
      away: 'KT',
      homeFlag: '🎮',
      awayFlag: '🎮',
      date: '07-19',
      time: '18:00',
    ),
  ];

  static const schedules = [
    ScheduleItem(
      home: '西班牙',
      away: '沙特阿拉伯',
      time: '06/15 03:00',
      league: '小组赛 H组',
      isLive: true,
    ),
    ScheduleItem(
      home: '比利时',
      away: '伊朗',
      time: '06/15 06:00',
      league: '小组赛 G组',
      isLive: true,
    ),
    ScheduleItem(
      home: '乌拉圭',
      away: '佛得角',
      time: '06/16 03:00',
      league: '小组赛 H组',
      isLive: false,
    ),
    ScheduleItem(
      home: '新西兰',
      away: '埃及',
      time: '06/16 06:00',
      league: '小组赛 G组',
      isLive: false,
    ),
    ScheduleItem(
      home: '挪威',
      away: '塞内加尔',
      time: '06/17 03:00',
      league: '小组赛 I组',
      isLive: false,
    ),
    ScheduleItem(
      home: '法国',
      away: '伊拉克',
      time: '06/17 09:00',
      league: '小组赛',
      isLive: false,
    ),
    ScheduleItem(
      home: '湖人',
      away: '勇士',
      time: '今晚 10:30',
      league: 'NBA 常规赛',
      isLive: true,
    ),
    ScheduleItem(
      home: 'KT',
      away: 'T1',
      time: '明天 18:00',
      league: '全球总决赛',
      isLive: false,
    ),
  ];

  static const notifs = [
    AppNotification(
      title: '比赛提醒',
      body: '西班牙 vs 沙特阿拉伯 即将开赛',
      time: '2分钟前',
      unread: true,
    ),
    AppNotification(
      title: '主播开播',
      body: '阿巴直播 开始直播了',
      time: '15分钟前',
      unread: true,
    ),
    AppNotification(
      title: '系统通知',
      body: '每日任务奖励已到账',
      time: '1小时前',
      unread: false,
    ),
    AppNotification(
      title: '关注动态',
      body: '你关注的 决胜时刻 更新了集锦',
      time: '3小时前',
      unread: false,
    ),
    AppNotification(
      title: '活动',
      body: '世界杯竞猜活动火热进行中',
      time: '昨天',
      unread: false,
    ),
  ];
}

class ScheduleItem {
  const ScheduleItem({
    required this.home,
    required this.away,
    required this.time,
    required this.league,
    required this.isLive,
  });
  final String home;
  final String away;
  final String time;
  final String league;
  final bool isLive;

  bool get isBasketball => league.contains(AppStrings.nba);
  bool get isEsports =>
      league.contains('总决赛') || league.contains(AppStrings.esports);
  bool get isWorldCup => league.contains(AppStrings.worldCup);
}

class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.title,
    required this.body,
    required this.domains,
    required this.footer,
    required this.badge,
    required this.colors,
  });

  final String id;
  final String title;
  final String body;
  final String domains;
  final String footer;
  final String badge;
  final List<Color> colors;

  BadgeType get badgeType => BadgeTypeX.fromBadge(badge);
}

enum ScheduleMatchStatus { live, inProgress, upcoming, finished }

class ScheduleDay {
  const ScheduleDay({
    required this.id,
    required this.label,
    required this.subLabel,
    this.isToday = false,
  });

  final String id;
  final String label;
  final String subLabel;
  final bool isToday;
}

class ScheduleMatch {
  const ScheduleMatch({
    required this.id,
    required this.dayId,
    required this.sport,
    required this.time,
    required this.league,
    required this.home,
    required this.away,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    required this.homeColor,
    required this.awayColor,
  });

  final String id;
  final String dayId;
  final SportType sport;
  final String time;
  final String league;
  final String home;
  final String away;
  final int homeScore;
  final int awayScore;
  final ScheduleMatchStatus status;
  final Color homeColor;
  final Color awayColor;

  String get statusLabel {
    switch (status) {
      case ScheduleMatchStatus.live:
        return AppStrings.statusLive;
      case ScheduleMatchStatus.inProgress:
        return AppStrings.statusInProgress;
      case ScheduleMatchStatus.upcoming:
        return AppStrings.statusUpcoming;
      case ScheduleMatchStatus.finished:
        return AppStrings.statusFinished;
    }
  }

  bool get isWatchable =>
      status == ScheduleMatchStatus.live ||
      status == ScheduleMatchStatus.inProgress;
}

class UpcomingMatch {
  const UpcomingMatch({
    required this.id,
    required this.league,
    required this.home,
    required this.away,
    required this.homeFlag,
    required this.awayFlag,
    required this.date,
    required this.time,
  });

  final String id;
  final String league;
  final String home;
  final String away;
  final String homeFlag;
  final String awayFlag;
  final String date;
  final String time;

  bool get isWorldCup => league.contains(AppStrings.worldCup);
  bool get isNba => league.contains(AppStrings.nba);
  bool get isEsports =>
      league.contains('总决赛') || league.contains(AppStrings.esports);
}

class AppNotification {
  const AppNotification({
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
  });
  final String title;
  final String body;
  final String time;
  final bool unread;
}
