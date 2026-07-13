import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../models/live_stream.dart';
import 'mock_data.dart';

/// Global user state for profile features.
final userStore = UserStore();

class UserProfile {
  UserProfile({
    this.nickname = AppStrings.defaultNickname,
    this.userId = '88886666',
    this.bio = AppStrings.defaultBio,
    this.gender = AppStrings.defaultGender,
    this.region = AppStrings.defaultRegion,
  });

  String nickname;
  String userId;
  String bio;
  String gender;
  String region;
}

class UserRelation {
  UserRelation({
    required this.id,
    required this.name,
    required this.subtitle,
    this.isFollowing = false,
    this.avatarColor = const Color(0xFF7B2FFF),
  });

  final String id;
  final String name;
  final String subtitle;
  bool isFollowing;
  final Color avatarColor;
}

class WatchRecord {
  WatchRecord({
    required this.stream,
    required this.watchedAt,
  });

  final LiveStream stream;
  final DateTime watchedAt;
}

class GiftRecord {
  GiftRecord({
    required this.name,
    required this.icon,
    required this.count,
    required this.from,
    required this.time,
    required this.coinValue,
  });

  final String name;
  final IconData icon;
  final int count;
  final String from;
  final String time;
  final int coinValue;
}

class DailyTask {
  DailyTask({
    required this.id,
    required this.title,
    required this.desc,
    required this.reward,
    required this.target,
    this.progress = 0,
    this.claimed = false,
  });

  final String id;
  final String title;
  final String desc;
  final int reward;
  final int target;
  int progress;
  bool claimed;

  bool get completed => progress >= target;
}

class BetRecord {
  BetRecord({
    required this.id,
    required this.match,
    required this.prediction,
    required this.odds,
    required this.stake,
    required this.status, // pending / win / lose
    required this.time,
  });

  final String id;
  final String match;
  final String prediction;
  final double odds;
  final int stake;
  String status;
  final String time;

  int get potentialWin => (stake * odds).round();
}

class PointRecord {
  PointRecord({
    required this.title,
    required this.amount,
    required this.time,
  });

  final String title;
  final int amount;
  final String time;
}

class WalletTx {
  WalletTx({
    required this.title,
    required this.amount,
    required this.time,
    required this.isIncome,
  });

  final String title;
  final double amount;
  final String time;
  final bool isIncome;
}

class AppSettings {
  bool pushEnabled = true;
  bool matchReminder = true;
  bool hostNotify = true;
  bool darkMode = false;
  bool autoPlay = true;
}

class UserStore extends ChangeNotifier {
  UserProfile profile = UserProfile();
  int likesReceived = 1200;
  int points = 880;
  double balance = 128.50;
  int coins = 2680;

  final AppSettings settings = AppSettings();

  late List<UserRelation> following;
  late List<UserRelation> followers;
  late List<WatchRecord> history;
  late List<LiveStream> favorites;
  late List<GiftRecord> gifts;
  late List<DailyTask> tasks;
  late List<BetRecord> bets;
  late List<PointRecord> pointHistory;
  late List<WalletTx> walletTxs;
  final Set<String> reservedMatchIds = {};

  UserStore() {
    _init();
  }

  void _init() {
    following = [
      UserRelation(
        id: 'h1',
        name: '黑马逆袭',
        subtitle: '足球解说 · 12.3w 粉丝',
        isFollowing: true,
        avatarColor: const Color(0xFFFF2D78),
      ),
      UserRelation(
        id: 'h2',
        name: '决胜时刻',
        subtitle: '世界杯专题 · 8.1w 粉丝',
        isFollowing: true,
        avatarColor: const Color(0xFF7B2FFF),
      ),
      UserRelation(
        id: 'h3',
        name: '阿巴直播',
        subtitle: '综合体育 · 56w 粉丝',
        isFollowing: true,
        avatarColor: const Color(0xFF39E75F),
      ),
      UserRelation(
        id: 'h4',
        name: '篮球火神',
        subtitle: 'NBA · 3.2w 粉丝',
        isFollowing: true,
        avatarColor: const Color(0xFF552583),
      ),
      UserRelation(
        id: 'h5',
        name: '电竞王子',
        subtitle: '英雄联盟 · 22w 粉丝',
        isFollowing: true,
        avatarColor: const Color(0xFFE0AA3E),
      ),
    ];

    followers = [
      UserRelation(
        id: 'f1',
        name: '球迷001',
        subtitle: '互相关注',
        isFollowing: true,
        avatarColor: const Color(0xFF2196F3),
      ),
      UserRelation(
        id: 'f2',
        name: '夜猫子',
        subtitle: '关注了你',
        isFollowing: false,
        avatarColor: const Color(0xFF9C27B0),
      ),
      UserRelation(
        id: 'f3',
        name: '金球先生',
        subtitle: '关注了你',
        isFollowing: false,
        avatarColor: const Color(0xFFFF9800),
      ),
      UserRelation(
        id: 'f4',
        name: '体育迷A',
        subtitle: '关注了你',
        isFollowing: true,
        avatarColor: const Color(0xFF4CAF50),
      ),
      UserRelation(
        id: 'f5',
        name: '小透明',
        subtitle: '关注了你',
        isFollowing: false,
        avatarColor: const Color(0xFFE91E63),
      ),
      UserRelation(
        id: 'f6',
        name: '路过的',
        subtitle: '关注了你',
        isFollowing: false,
        avatarColor: const Color(0xFF00BCD4),
      ),
    ];

    final streams = MockData.streams;
    LiveStream? at(int i) =>
        (i >= 0 && i < streams.length) ? streams[i] : null;

    history = [
      for (final entry in <(int, Duration)>[
        (0, const Duration(minutes: 30)),
        (8, const Duration(hours: 2)),
        (10, const Duration(hours: 5)),
        (20, const Duration(days: 1)),
        (23, const Duration(days: 1, hours: 3)),
        (15, const Duration(days: 2)),
      ])
        if (at(entry.$1) != null)
          WatchRecord(
            stream: at(entry.$1)!,
            watchedAt: DateTime.now().subtract(entry.$2),
          ),
    ];

    favorites = [
      for (final i in [0, 6, 11, 21, 24])
        if (at(i) != null) at(i)!,
    ];

    gifts = [
      GiftRecord(
        name: AppStrings.rocket,
        icon: Icons.rocket_launch,
        count: 12,
        from: '球迷001',
        time: '今天 14:20',
        coinValue: 500,
      ),
      GiftRecord(
        name: AppStrings.footballGift,
        icon: Icons.sports_soccer,
        count: 88,
        from: '夜猫子',
        time: '今天 12:05',
        coinValue: 10,
      ),
      GiftRecord(
        name: AppStrings.trophy,
        icon: Icons.emoji_events,
        count: 3,
        from: '金球先生',
        time: '昨天',
        coinValue: 1000,
      ),
      GiftRecord(
        name: AppStrings.flower,
        icon: Icons.local_florist,
        count: 200,
        from: '小透明',
        time: '昨天',
        coinValue: 1,
      ),
      GiftRecord(
        name: AppStrings.sportsCar,
        icon: Icons.directions_car,
        count: 1,
        from: '体育迷A',
        time: '3天前',
        coinValue: 5000,
      ),
    ];

    tasks = [
      DailyTask(
        id: 't1',
        title: AppStrings.taskCheckIn,
        desc: AppStrings.taskCheckInDesc,
        reward: 10,
        target: 1,
        progress: 0,
      ),
      DailyTask(
        id: 't2',
        title: AppStrings.taskWatchLive,
        desc: AppStrings.taskWatchLiveDesc,
        reward: 30,
        target: 30,
        progress: 12,
      ),
      DailyTask(
        id: 't3',
        title: AppStrings.taskSendDanmaku,
        desc: AppStrings.taskSendDanmakuDesc,
        reward: 15,
        target: 3,
        progress: 1,
      ),
      DailyTask(
        id: 't4',
        title: AppStrings.taskShareLive,
        desc: AppStrings.taskShareLiveDesc,
        reward: 20,
        target: 1,
        progress: 0,
      ),
      DailyTask(
        id: 't5',
        title: AppStrings.taskFollowHost,
        desc: AppStrings.taskFollowHostDesc,
        reward: 15,
        target: 1,
        progress: 0,
      ),
      DailyTask(
        id: 't6',
        title: AppStrings.taskCommunity,
        desc: AppStrings.taskCommunityDesc,
        reward: 10,
        target: 1,
        progress: 1,
        claimed: false,
      ),
    ];

    bets = [
      BetRecord(
        id: 'b1',
        match: '西班牙 vs 沙特阿拉伯',
        prediction: '主胜',
        odds: 1.65,
        stake: 50,
        status: 'pending',
        time: '今天 10:00',
      ),
      BetRecord(
        id: 'b2',
        match: '湖人 vs 勇士',
        prediction: '客胜',
        odds: 2.10,
        stake: 30,
        status: 'win',
        time: '昨天',
      ),
      BetRecord(
        id: 'b3',
        match: 'KT vs T1',
        prediction: 'T1 胜',
        odds: 1.85,
        stake: 100,
        status: 'lose',
        time: '2天前',
      ),
      BetRecord(
        id: 'b4',
        match: '法国 vs 伊拉克',
        prediction: '大球 2.5',
        odds: 1.90,
        stake: 40,
        status: 'pending',
        time: '今天 09:30',
      ),
    ];

    pointHistory = [
      PointRecord(title: AppStrings.pointCheckIn, amount: 10, time: '昨天'),
      PointRecord(
        title: AppStrings.pointWatchReward,
        amount: 30,
        time: '昨天',
      ),
      PointRecord(title: AppStrings.pointBetWin, amount: 63, time: '昨天'),
      PointRecord(title: AppStrings.pointRedeemGift, amount: -100, time: '3天前'),
      PointRecord(title: AppStrings.pointNewUser, amount: 100, time: '上周'),
    ];

    walletTxs = [
      WalletTx(
        title: AppStrings.txRecharge,
        amount: 100,
        time: '今天 11:00',
        isIncome: true,
      ),
      WalletTx(
        title: AppStrings.txBuyGift(AppStrings.rocket),
        amount: -50,
        time: '今天 14:20',
        isIncome: false,
      ),
      WalletTx(
        title: AppStrings.txBetReturn,
        amount: 63,
        time: '昨天',
        isIncome: true,
      ),
      WalletTx(
        title: AppStrings.txWithdraw,
        amount: -20,
        time: '3天前',
        isIncome: false,
      ),
    ];
  }

  int get followingCount => following.where((e) => e.isFollowing).length;
  int get followersCount => followers.length;

  String get likesLabel {
    if (likesReceived >= 1000) {
      final k = likesReceived / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return '$likesReceived';
  }

  void updateProfile({
    String? nickname,
    String? bio,
    String? gender,
    String? region,
  }) {
    if (nickname != null) profile.nickname = nickname;
    if (bio != null) profile.bio = bio;
    if (gender != null) profile.gender = gender;
    if (region != null) profile.region = region;
    notifyListeners();
  }

  void toggleFollow(UserRelation user) {
    user.isFollowing = !user.isFollowing;
    if (user.isFollowing && !following.any((e) => e.id == user.id)) {
      following.insert(
        0,
        UserRelation(
          id: user.id,
          name: user.name,
          subtitle: user.subtitle,
          isFollowing: true,
          avatarColor: user.avatarColor,
        ),
      );
    } else if (!user.isFollowing) {
      following.removeWhere((e) => e.id == user.id);
    }
    notifyListeners();
  }

  void unfollowById(String id) {
    following.removeWhere((e) => e.id == id);
    for (final f in followers) {
      if (f.id == id) f.isFollowing = false;
    }
    notifyListeners();
  }

  void removeHistory(WatchRecord record) {
    history.remove(record);
    notifyListeners();
  }

  void clearHistory() {
    history.clear();
    notifyListeners();
  }

  void toggleFavorite(LiveStream stream) {
    final idx = favorites.indexWhere((e) => e.id == stream.id);
    if (idx >= 0) {
      favorites.removeAt(idx);
    } else {
      favorites.insert(0, stream);
    }
    notifyListeners();
  }

  bool isFavorite(String streamId) => favorites.any((e) => e.id == streamId);

  void removeFavorite(LiveStream stream) {
    favorites.removeWhere((e) => e.id == stream.id);
    notifyListeners();
  }

  void claimTask(DailyTask task) {
    if (!task.completed || task.claimed) return;
    task.claimed = true;
    points += task.reward;
    pointHistory.insert(
      0,
      PointRecord(
        title: task.title,
        amount: task.reward,
        time: AppStrings.justNow,
      ),
    );
    notifyListeners();
  }

  /// Simulate completing a task step (for demo buttons).
  void progressTask(String taskId, [int amount = 1]) {
    final task = tasks.cast<DailyTask?>().firstWhere(
          (t) => t?.id == taskId,
          orElse: () => null,
        );
    if (task == null || task.claimed) return;
    task.progress = (task.progress + amount).clamp(0, task.target);
    notifyListeners();
  }

  void checkIn() {
    final task = tasks.where((t) => t.id == 't1').firstOrNull;
    if (task == null) return;
    if (task.progress < task.target) {
      task.progress = task.target;
      notifyListeners();
    }
  }

  void addBet({
    required String match,
    required String prediction,
    required double odds,
    required int stake,
  }) {
    if (points < stake) return;
    points -= stake;
    bets.insert(
      0,
      BetRecord(
        id: 'b${DateTime.now().millisecondsSinceEpoch}',
        match: match,
        prediction: prediction,
        odds: odds,
        stake: stake,
        status: 'pending',
        time: AppStrings.justNow,
      ),
    );
    pointHistory.insert(
      0,
      PointRecord(
        title: AppStrings.txBet,
        amount: -stake,
        time: AppStrings.justNow,
      ),
    );
    notifyListeners();
  }

  void recharge(double amount) {
    balance += amount;
    walletTxs.insert(
      0,
      WalletTx(
        title: AppStrings.txRecharge,
        amount: amount,
        time: AppStrings.justNow,
        isIncome: true,
      ),
    );
    // Bonus coins
    coins += (amount * 10).round();
    notifyListeners();
  }

  void withdraw(double amount) {
    if (amount > balance) return;
    balance -= amount;
    walletTxs.insert(
      0,
      WalletTx(
        title: AppStrings.txWithdraw,
        amount: -amount,
        time: AppStrings.justNow,
        isIncome: false,
      ),
    );
    notifyListeners();
  }

  void buyCoins(int coinAmount, double cost) {
    if (cost > balance) return;
    balance -= cost;
    coins += coinAmount;
    walletTxs.insert(
      0,
      WalletTx(
        title: AppStrings.txBuyCoins(coinAmount),
        amount: -cost,
        time: AppStrings.justNow,
        isIncome: false,
      ),
    );
    notifyListeners();
  }

  void exchangePoints(int cost, int coinGain) {
    if (points < cost) return;
    points -= cost;
    coins += coinGain;
    pointHistory.insert(
      0,
      PointRecord(
        title: AppStrings.txExchangeCoins,
        amount: -cost,
        time: AppStrings.justNow,
      ),
    );
    notifyListeners();
  }

  void updateSettings(void Function(AppSettings s) fn) {
    fn(settings);
    notifyListeners();
  }

  void clearCache() {
    // Demo only — just notify
    notifyListeners();
  }

  // ── Live room helpers ──────────────────────────────────────────

  bool isFollowingHost(String hostName) {
    return following.any((e) => e.name == hostName && e.isFollowing);
  }

  /// Follow a host by display name. Returns true if newly followed.
  bool followHost(String hostName, {String? subtitle}) {
    final existing = following.cast<UserRelation?>().firstWhere(
          (e) => e?.name == hostName,
          orElse: () => null,
        );
    if (existing != null) {
      if (existing.isFollowing) return false;
      existing.isFollowing = true;
      progressTask('t5');
      notifyListeners();
      return true;
    }
    following.insert(
      0,
      UserRelation(
        id: 'host_${hostName.hashCode}',
        name: hostName,
        subtitle: subtitle ?? AppStrings.hostSubtitle,
        isFollowing: true,
        avatarColor: const Color(0xFFFF2D78),
      ),
    );
    progressTask('t5');
    notifyListeners();
    return true;
  }

  void unfollowHost(String hostName) {
    following.removeWhere((e) => e.name == hostName);
    notifyListeners();
  }

  void addWatchHistory(LiveStream stream) {
    history.removeWhere((h) => h.stream.id == stream.id);
    history.insert(0, WatchRecord(stream: stream, watchedAt: DateTime.now()));
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    notifyListeners();
  }

  /// Spend coins to send a gift. Returns false if not enough coins.
  bool sendGift({
    required String name,
    required IconData icon,
    required int unitPrice,
    int count = 1,
  }) {
    final total = unitPrice * count;
    if (coins < total) return false;
    coins -= total;
    walletTxs.insert(
      0,
      WalletTx(
        title: AppStrings.txSendGift(name, count),
        amount: -(total / 10.0),
        time: AppStrings.justNow,
        isIncome: false,
      ),
    );
    // Also record as received-style gift log for host room (sent by me)
    gifts.insert(
      0,
      GiftRecord(
        name: name,
        icon: icon,
        count: count,
        from: profile.nickname,
        time: AppStrings.justNow,
        coinValue: unitPrice,
      ),
    );
    notifyListeners();
    return true;
  }

  void onChatSent() => progressTask('t3');

  void onLiveShared() => progressTask('t4');

  void onCommunityInteract() => progressTask('t6', 1);

  void onWatchMinute() => progressTask('t2', 1);

  bool isMatchReserved(String matchId) => reservedMatchIds.contains(matchId);

  /// Toggle match reservation. Returns true if now reserved.
  bool toggleMatchReserve(String matchId) {
    if (reservedMatchIds.contains(matchId)) {
      reservedMatchIds.remove(matchId);
      notifyListeners();
      return false;
    }
    reservedMatchIds.add(matchId);
    notifyListeners();
    return true;
  }
}
