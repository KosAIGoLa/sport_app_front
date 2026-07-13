import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_strings.dart';
import '../data/user_store.dart';
import '../models/live_stream.dart';
import '../player/live_player_suite.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_scaffold.dart';

/// 赛事直播详情页（对齐 img5）
class LiveDetailPage extends StatefulWidget {
  const LiveDetailPage({super.key, required this.stream});

  final LiveStream stream;

  @override
  State<LiveDetailPage> createState() => _LiveDetailPageState();
}

class _ChatMsg {
  _ChatMsg({
    required this.user,
    required this.text,
    this.level = 1,
    this.isSelf = false,
    this.isSystem = false,
    this.isGift = false,
    this.isWelcome = false,
    this.isLink = false,
  });

  final String user;
  final String text;
  final int level;
  final bool isSelf;
  final bool isSystem;
  final bool isGift;
  final bool isWelcome;
  final bool isLink;
}

class _GiftOption {
  const _GiftOption(this.name, this.icon, this.price, this.color);
  final String name;
  final IconData icon;
  final int price;
  final Color color;
}

class _LiveDetailPageState extends State<LiveDetailPage>
    with TickerProviderStateMixin {
  final _chatCtrl = TextEditingController();
  final _chatFocus = FocusNode();
  final _chatScroll = ScrollController();
  final _random = Random();
  final _playerKey = GlobalKey<LivePlayerViewState>();
  final _marqueeCtrlRoom = LiveMarqueeController();

  late List<_ChatMsg> _messages;
  late bool _playing;
  late bool _following;
  late bool _favorited;
  late int _viewers;
  late List<LiveSource> _playSources;
  int _sourceIndex = 0;

  bool _muted = false;
  bool _soundTip = true;
  bool _danmakuOn = true;
  bool _checkedIn = false;
  bool _pipVisible = true;
  String _quality = AppStrings.qualityHD;
  int _tab = 0;
  int _unreadPrivate = 3;
  int _giftAnimKey = 0;
  String? _lastGiftName;
  IconData? _lastGiftIcon;

  // Match stats (mock live)
  int _homeCorners = 3;
  int _awayCorners = 3;
  final int _homeYellow = 0;
  final int _awayYellow = 1;
  final int _homeRed = 0;
  final int _awayRed = 0;
  int _homePoss = 43;
  int _awayPoss = 57;
  final int _homeScore = 1;
  final int _awayScore = 1;
  String _matchMinute = "74'";

  Timer? _watchTimer;
  Timer? _autoChatTimer;
  Timer? _danmakuTimer;
  Timer? _statsTimer;
  late final AnimationController _marqueeCtrl;

  static const _tabs = [
    AppStrings.square,
    AppStrings.hostPrivateChat,
    AppStrings.groupChat,
    AppStrings.activity,
    AppStrings.matchSituationTab,
    AppStrings.leaderboard,
    AppStrings.livePreview,
  ];

  static const _gifts = [
    _GiftOption('鲜花', Icons.local_florist, 1, Color(0xFFFF80AB)),
    _GiftOption('足球', Icons.sports_soccer, 10, Color(0xFF42A5F5)),
    _GiftOption('点赞', Icons.thumb_up, 5, Color(0xFFFFCA28)),
    _GiftOption('火箭', Icons.rocket_launch, 500, Color(0xFFFF7043)),
    _GiftOption('奖杯', Icons.emoji_events, 1000, Color(0xFFFFD54F)),
    _GiftOption('跑车', Icons.directions_car, 5000, Color(0xFFE040FB)),
    _GiftOption('游艇', Icons.sailing, 10000, Color(0xFF26C6DA)),
    _GiftOption('城堡', Icons.castle, 20000, Color(0xFFAB47BC)),
  ];

  static const _botUsers = [
    ('用户2163', 1),
    ('已进裙', 1),
    ('最近特别红', 6),
    ('打倒庄狗', 5),
    ('美人胚', 1),
    ('用户ol47d1', 1),
    ('好大一只锅', 1),
    ('用户8843', 1),
  ];

  static const _botTexts = [
    '就是因为控角所以踢不进去',
    '角都不刷',
    '这边输麻了',
    '狗杂种落后,还TM一直倒脚,节奏慢的要死',
    '大2阵亡了',
    '速度2-0,我好睡觉',
    '连续来3球行不行',
    '现在中超都喝水了',
    '挪超不喝水吧？',
    '感觉真不想赢',
  ];

  static const _danmakuPool = [
    '挪超 萨普斯堡 又是个 小也行啊',
    '是 vk 水也不行啊',
    '挪超不喝水吧？',
    '现在中超都喝水了 我超威',
    '是全主力吗?感觉真不想赢',
    '忘记补单了',
    '这踢的',
    '给我日它',
    '大2阵亡了',
    '速度2-0',
  ];

  LiveStream get stream => widget.stream;

  LiveSource get _currentSource {
    if (_playSources.isEmpty) {
      return StreamUrlResolver.resolve(stream).first;
    }
    final i = _sourceIndex.clamp(0, _playSources.length - 1);
    return _playSources[i];
  }

  @override
  void initState() {
    super.initState();
    _playSources = StreamUrlResolver.resolve(stream);
    _playing = userStore.settings.autoPlay;
    _following = userStore.isFollowingHost(stream.hostName);
    _favorited = userStore.isFavorite(stream.id);
    _viewers = stream.viewers;

    _messages = [
      _ChatMsg(
        user: AppStrings.system,
        text: AppStrings.welcomeToRoom(userStore.profile.nickname),
        isWelcome: true,
        level: 1,
      ),
      _ChatMsg(
        user: '用户8843',
        text: AppStrings.enterRoom,
        isWelcome: true,
        level: 1,
      ),
      _ChatMsg(
        user: '链接',
        text: 'https://vip1.fmsp5.top/s3/jykypa',
        isLink: true,
        level: 1,
      ),
      _ChatMsg(user: '用户2163', text: '就是因为控角所以踢不进去', level: 1),
      _ChatMsg(user: '已进裙', text: '角都不刷', level: 1),
      _ChatMsg(user: '最近特别红', text: '这边输麻了', level: 6),
      _ChatMsg(
        user: '打倒庄狗',
        text: '狗杂种落后,还TM一直倒脚,节奏慢的要死',
        level: 5,
      ),
      _ChatMsg(user: '美人胚', text: '大2阵亡了', level: 1),
      _ChatMsg(user: '用户ol47d1', text: '速度2-0,我好睡觉', level: 1),
      _ChatMsg(user: '好大一只锅', text: '连续来3球行不行', level: 1),
    ];

    userStore.addWatchHistory(stream);

    _marqueeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _watchTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_playing) userStore.onWatchMinute();
    });

    _autoChatTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _tab != 0) return;
      final bot = _botUsers[_random.nextInt(_botUsers.length)];
      _appendChat(
        _ChatMsg(
          user: bot.$1,
          text: _botTexts[_random.nextInt(_botTexts.length)],
          level: bot.$2,
        ),
      );
    });

    _danmakuTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (!mounted || !_danmakuOn || !_playing) return;
      final text = _danmakuPool[_random.nextInt(_danmakuPool.length)];
      // Play danmaku on player suite layer only
      _marqueeCtrlRoom.pushDanmaku(text);
    });

    _statsTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      setState(() {
        _homePoss = (40 + _random.nextInt(20)).clamp(30, 70);
        _awayPoss = 100 - _homePoss;
        if (_random.nextDouble() < 0.3) _homeCorners++;
        if (_random.nextDouble() < 0.3) _awayCorners++;
        final min = int.tryParse(_matchMinute.replaceAll("'", '')) ?? 74;
        if (min < 90) _matchMinute = "${min + 1}'";
      });
    });

    // initial danmaku on player suite
    for (var i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: 400 * i), () {
        if (!mounted || !_danmakuOn) return;
        _marqueeCtrlRoom.pushDanmaku(
          _danmakuPool[_random.nextInt(_danmakuPool.length)],
        );
      });
    }
  }

  @override
  void dispose() {
    _watchTimer?.cancel();
    _autoChatTimer?.cancel();
    _danmakuTimer?.cancel();
    _statsTimer?.cancel();
    _marqueeCtrl.dispose();
    _marqueeCtrlRoom.dispose();
    _chatCtrl.dispose();
    _chatFocus.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  void _appendChat(_ChatMsg msg) {
    setState(() => _messages.add(msg));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendChat() {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    _chatCtrl.clear();
    _appendChat(
      _ChatMsg(
        user: userStore.profile.nickname,
        text: text,
        isSelf: true,
        level: 3,
      ),
    );
    if (_danmakuOn) {
      // 播放器套件 · 弹幕
      _marqueeCtrlRoom.pushDanmaku(
        text,
        color: AppColors.softPink,
        highlight: true,
      );
    }
    userStore.onChatSent();
    _chatFocus.unfocus();
  }

  void _toggleFollow() {
    if (_following) {
      showConfirmDialog(
        context,
        title: AppStrings.unfollow,
        content: AppStrings.unfollowConfirm(stream.hostName),
        confirmText: AppStrings.unfollow,
      ).then((ok) {
        if (!ok || !mounted) return;
        userStore.unfollowHost(stream.hostName);
        setState(() => _following = false);
        showAppSnack(context, AppStrings.unfollowed);
      });
    } else {
      userStore.followHost(stream.hostName, subtitle: stream.subtitle);
      setState(() => _following = true);
      _appendChat(
        _ChatMsg(
          user: AppStrings.system,
          text: AppStrings.followSystemMsg(stream.hostName),
          isSystem: true,
        ),
      );
      showAppSnack(context, AppStrings.followSuccess);
    }
  }

  Future<void> _share() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  AppStrings.shareLive,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text(AppStrings.copyLink),
                onTap: () => Navigator.pop(ctx, AppStrings.copyLink),
              ),
              ListTile(
                leading: const Icon(Icons.chat),
                title: const Text(AppStrings.weChatFriend),
                onTap: () => Navigator.pop(ctx, AppStrings.weChat),
              ),
              ListTile(
                leading: const Icon(Icons.camera),
                title: const Text(AppStrings.moments),
                onTap: () => Navigator.pop(ctx, AppStrings.momentsResult),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted || result == null) return;
    if (result == AppStrings.copyLink) {
      await Clipboard.setData(
        ClipboardData(text: 'https://sport.demo/live/${stream.id}'),
      );
      if (!mounted) return;
      showAppSnack(context, AppStrings.linkCopied);
    } else {
      showAppSnack(context, AppStrings.sharedTo(result));
    }
    userStore.onLiveShared();
  }

  void _checkIn() {
    if (_checkedIn) {
      showAppSnack(context, AppStrings.checkedInToday);
      return;
    }
    setState(() => _checkedIn = true);
    userStore.checkIn();
    final task = userStore.tasks.where((t) => t.id == 't1').firstOrNull;
    if (task != null && task.completed && !task.claimed) {
      userStore.claimTask(task);
    }
    _appendChat(
      _ChatMsg(
        user: AppStrings.system,
        text: AppStrings.checkInSuccessPoints,
        isSystem: true,
      ),
    );
    showAppSnack(context, AppStrings.checkInSuccess);
  }

  void _showGiftPanel() {
    var selected = 0;
    var count = 1;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final gift = _gifts[selected];
            final total = gift.price * count;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Text(
                          AppStrings.sendGift,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        ListenableBuilder(
                          listenable: userStore,
                          builder: (_, _) => Text(
                            AppStrings.coinsLabel(userStore.coins),
                            style: const TextStyle(
                              color: Color(0xFFFFB300),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _gifts.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85,
                      ),
                      itemBuilder: (_, i) {
                        final g = _gifts[i];
                        final sel = selected == i;
                        return GestureDetector(
                          onTap: () => setModal(() => selected = i),
                          child: Container(
                            decoration: BoxDecoration(
                              color: sel
                                  ? g.color.withValues(alpha: 0.2)
                                  : const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: sel ? g.color : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(g.icon, color: g.color, size: 28),
                                Text(
                                  g.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${g.price}',
                                  style: const TextStyle(
                                    color: Color(0xFFFFB300),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final n in [1, 10, 66, 188])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text('$n'),
                              selected: count == n,
                              selectedColor:
                                  AppColors.hotPink.withValues(alpha: 0.3),
                              labelStyle: TextStyle(
                                color: count == n
                                    ? AppColors.hotPink
                                    : Colors.white70,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setModal(() => count = n),
                            ),
                          ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            final ok = userStore.sendGift(
                              name: gift.name,
                              icon: gift.icon,
                              unitPrice: gift.price,
                              count: count,
                            );
                            if (!ok) {
                              showAppSnack(ctx, AppStrings.insufficientCoins);
                              return;
                            }
                            Navigator.pop(ctx);
                            setState(() {
                              _giftAnimKey++;
                              _lastGiftName = gift.name;
                              _lastGiftIcon = gift.icon;
                            });
                            _appendChat(
                              _ChatMsg(
                                user: userStore.profile.nickname,
                                text: AppStrings.sentGift(gift.name, count),
                                isSelf: true,
                                isGift: true,
                                level: 3,
                              ),
                            );
                            showAppSnack(
                              context,
                              AppStrings.giftSuccess(total),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.hotPink,
                          ),
                          child: Text(AppStrings.sendGiftButton(total)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEmojiPicker() {
    const emojis = ['😀', '😂', '🔥', '⚽', '💪', '👍', '❤️', '🎉', '😭', '👏', '🚀', '🏆'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final e in emojis)
                  GestureDetector(
                    onTap: () {
                      _chatCtrl.text = '${_chatCtrl.text}$e';
                      _chatCtrl.selection = TextSelection.fromPosition(
                        TextPosition(offset: _chatCtrl.text.length),
                      );
                      Navigator.pop(ctx);
                      _chatFocus.requestFocus();
                    },
                    child: Text(e, style: const TextStyle(fontSize: 28)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMore() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  _favorited ? Icons.favorite : Icons.favorite_border,
                  color: AppColors.hotPink,
                ),
                title: Text(
                    _favorited ? AppStrings.unfavorite : AppStrings.favorite),
                onTap: () {
                  Navigator.pop(ctx);
                  userStore.toggleFavorite(stream);
                  setState(() => _favorited = userStore.isFavorite(stream.id));
                  showAppSnack(
                    context,
                    _favorited ? AppStrings.favorited : AppStrings.unfavorited,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.high_quality),
                title: Text(AppStrings.qualityCurrent(_quality)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickQuality();
                },
              ),
              ListTile(
                leading: Icon(_danmakuOn ? Icons.subtitles : Icons.subtitles_off),
                title: Text(
                    _danmakuOn ? AppStrings.danmakuOff : AppStrings.danmakuOn),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _danmakuOn = !_danmakuOn);
                  _marqueeCtrlRoom.setDanmakuEnabled(_danmakuOn);
                  _playerKey.currentState?.setDanmakuEnabled(_danmakuOn);
                  showAppSnack(
                    context,
                    _danmakuOn
                        ? AppStrings.danmakuEnabled
                        : AppStrings.danmakuDisabled,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_in_picture_alt),
                title: Text(
                    _pipVisible ? AppStrings.hidePip : AppStrings.showPip),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _pipVisible = !_pipVisible);
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text(AppStrings.report),
                onTap: () {
                  Navigator.pop(ctx);
                  showAppSnack(context, AppStrings.reportSubmitted);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _togglePlayer() {
    _playerKey.currentState?.togglePlay();
  }

  Future<void> _setMuted(bool muted) async {
    setState(() => _muted = muted);
    await _playerKey.currentState?.setMuted(muted);
  }

  Future<void> _switchSource(int index, {String? qualityLabel}) async {
    if (index < 0 || index >= _playSources.length) return;
    setState(() {
      _sourceIndex = index;
      if (qualityLabel != null) _quality = qualityLabel;
    });
    await _playerKey.currentState?.switchSource(_playSources[index]);
    if (_muted) {
      await _playerKey.currentState?.setMuted(true);
    }
  }

  void _pickQuality() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppStrings.routeProtocol,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
              // Protocol sources (FLV / HLS / AES)
              for (var i = 0; i < _playSources.length; i++)
                ListTile(
                  leading: Icon(
                    _playSources[i].isFlv
                        ? Icons.bolt_rounded
                        : Icons.playlist_play_rounded,
                    color: i == _sourceIndex
                        ? AppColors.hotPink
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    _playSources[i].title ??
                        _playSources[i].resolvedProtocol.name.toUpperCase(),
                  ),
                  subtitle: Text(
                    _playSources[i].isFlv
                        ? AppStrings.flvLowLatency
                        : _playSources[i].encryption == HlsEncryption.aes128
                            ? AppStrings.hlsEncrypted
                            : AppStrings.hlsStandard,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: i == _sourceIndex
                      ? const Icon(Icons.check, color: AppColors.hotPink)
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    _switchSource(
                      i,
                      qualityLabel: _playSources[i].isFlv ? 'FLV' : 'HLS',
                    );
                    showAppSnack(
                      context,
                      AppStrings.switchedTo(
                        _playSources[i].resolvedProtocol.name.toUpperCase(),
                      ),
                    );
                  },
                ),
              const Divider(height: 1),
              // Soft quality labels (for multi-bitrate playlists later)
              for (final q in [
                AppStrings.qualitySmooth,
                AppStrings.qualitySD,
                AppStrings.qualityHD,
                AppStrings.qualityUHD,
              ])
                ListTile(
                  title: Text(
                    q,
                    style: TextStyle(
                      color: q == _quality ? AppColors.hotPink : null,
                      fontWeight: q == _quality ? FontWeight.w700 : null,
                    ),
                  ),
                  trailing: q == _quality
                      ? const Icon(Icons.check, color: AppColors.hotPink)
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _quality = q);
                    // Multi-bitrate: swap URL query e.g. ?qn=...
                    showAppSnack(context, AppStrings.qualitySwitched(q));
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Color _levelColor(int level) {
    if (level >= 6) return const Color(0xFF42A5F5);
    if (level >= 5) return const Color(0xFFE53935);
    if (level >= 3) return const Color(0xFFFF9800);
    return const Color(0xFF66BB6A);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final c1 = stream.color1;
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      // Keep video area stable; lift chat input with keyboard inset instead.
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          // ── Video area (FLV + encrypted m3u8 suite) ─────────
          SizedBox(
            height: top + 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Real player: FLV / HLS / AES-m3u8 + 弹幕播放
                LivePlayerView(
                  key: _playerKey,
                  source: _currentSource,
                  autoPlay: userStore.settings.autoPlay,
                  showControls: false,
                  fit: BoxFit.cover,
                  marquee: _marqueeCtrlRoom,
                  enableDanmaku: _danmakuOn,
                  showTicker: false,
                  onPlayingChanged: (v) {
                    if (mounted) setState(() => _playing = v);
                  },
                  onError: (e) {
                    if (!mounted) return;
                    showAppSnack(context, AppStrings.playbackError(e.toString()));
                  },
                ),
                // Soft gradient for HUD readability
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
                // Score HUD
                Center(
                  child: IgnorePointer(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_homeScore  -  $_awayScore',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(blurRadius: 8, color: Colors.black54),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${stream.homeTeam}  VS  ${stream.awayTeam}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black45),
                            ],
                          ),
                        ),
                        Text(
                          '$_matchMinute · $_quality · ${_currentSource.resolvedProtocol.name.toUpperCase()}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Gift float (non-interactive decoration)
                if (_lastGiftIcon != null)
                  Positioned(
                    left: 12,
                    bottom: 56,
                    child: IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_giftAnimKey),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1600),
                        onEnd: () {
                          if (mounted) {
                            setState(() {
                              _lastGiftIcon = null;
                              _lastGiftName = null;
                            });
                          }
                        },
                        builder: (context, t, child) {
                          return Opacity(
                            opacity: t < 0.2
                                ? t / 0.2
                                : t > 0.75
                                    ? (1 - t) / 0.25
                                    : 1,
                            child: Transform.translate(
                              offset: Offset(30 * t, -20 * t),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_lastGiftIcon, color: AppColors.fireOrange),
                              const SizedBox(width: 6),
                              Text(
                                AppStrings.sentGiftAnimation(_lastGiftName!),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                // Middle area: tap play/pause — leaves top/bottom bars free
                Positioned(
                  top: top + 48,
                  left: 0,
                  right: 0,
                  bottom: 84,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _togglePlayer,
                    onDoubleTap: () {
                      setState(() => _viewers += 1);
                      showAppSnack(context, '点赞 +1');
                    },
                  ),
                ),
                // Stats bar + host pip (above gesture layer)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                    color: Colors.black.withValues(alpha: 0.55),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E7D32),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.play_arrow,
                                  color: Colors.white, size: 12),
                              Text(
                                stream.hostName.length > 6
                                    ? stream.hostName.substring(0, 6)
                                    : stream.hostName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _StatChip(
                                    label: '角$_homeCorners-$_awayCorners',
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  _StatChip(
                                    label: '黄牌$_homeYellow-$_awayYellow',
                                    color: const Color(0xFFFFEB3B),
                                  ),
                                  const SizedBox(width: 6),
                                  _StatChip(
                                    label: '红牌$_homeRed-$_awayRed',
                                    color: const Color(0xFFFF5252),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    '$_homePoss%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: SizedBox(
                                        height: 6,
                                        child: Row(
                                          children: [
                                            Flexible(
                                              flex: _homePoss,
                                              child: Container(
                                                color: const Color(0xFFFFC107),
                                              ),
                                            ),
                                            Flexible(
                                              flex: _awayPoss,
                                              child: Container(
                                                color: const Color(0xFF42A5F5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$_awayPoss%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    '控球率',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_pipVisible)
                          GestureDetector(
                            onTap: () => showAppSnack(context, '主播镜头'),
                            child: Container(
                              width: 56,
                              height: 72,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white54),
                                gradient: LinearGradient(
                                  colors: [c1, AppColors.hotPink],
                                ),
                              ),
                              child: Stack(
                                children: [
                                  const Center(
                                    child: Icon(
                                      Icons.person,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _pipVisible = false),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white70,
                                        size: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Top bar MUST be last so back / mute / more receive taps
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: EdgeInsets.only(top: top),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.55),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: '返回',
                            onPressed: () {
                              final nav = Navigator.of(context);
                              if (nav.canPop()) {
                                nav.pop();
                              }
                            },
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${stream.homeTeam} vs ${stream.awayTeam}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _setMuted(!_muted),
                            icon: Icon(
                              _muted ? Icons.volume_off : Icons.volume_up,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            onPressed: _showMore,
                            icon: const Icon(
                              Icons.more_horiz,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Marquee ─────────────────────────────────────────
          Container(
            height: 28,
            color: const Color(0xFF1A1A1A),
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _marqueeCtrl,
                builder: (context, _) {
                  return Transform.translate(
                    offset: Offset(
                      MediaQuery.sizeOf(context).width -
                          _marqueeCtrl.value *
                              (MediaQuery.sizeOf(context).width + 520),
                      0,
                    ),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '辣分析，小9直播24小时为您保驾护航！全体主播为您全方位解说 · 文明观赛 理性发言',
                        maxLines: 1,
                        style: TextStyle(
                          color: Color(0xFFFFD54F),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Host action bar ─────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.hotPink,
                  child: Text(
                    stream.hostName.characters.first,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stream.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        stream.hostName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _ActionIcon(
                  icon: _following ? Icons.star : Icons.star_border,
                  label: _following ? '已关' : '关注',
                  color: _following ? AppColors.hotPink : AppColors.textPrimary,
                  onTap: _toggleFollow,
                ),
                _ActionIcon(
                  icon: Icons.ios_share,
                  label: '分享',
                  onTap: _share,
                ),
                _ActionIcon(
                  icon: Icons.calendar_today_outlined,
                  label: _checkedIn ? '已签' : '签到',
                  color: _checkedIn ? AppColors.primaryPurple : null,
                  onTap: _checkIn,
                ),
                _ActionIcon(
                  icon: Icons.card_giftcard,
                  label: '送礼物',
                  color: AppColors.fireOrange,
                  onTap: _showGiftPanel,
                ),
                _ActionIcon(
                  icon: _soundTip
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  label: _soundTip ? '提示音开' : '提示音关',
                  onTap: () {
                    setState(() => _soundTip = !_soundTip);
                    showAppSnack(
                      context,
                      _soundTip ? '进场提示音已开启' : '进场提示音已关闭',
                    );
                  },
                ),
              ],
            ),
          ),

          // ── Tabs ────────────────────────────────────────────
          Container(
            color: Colors.white,
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _tabs.length,
              itemBuilder: (context, i) {
                final selected = _tab == i;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _tab = i;
                      if (i == 1) _unreadPrivate = 0;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              _tabs[i],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w400,
                                color: selected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            if (i == 1 && _unreadPrivate > 0)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(left: 2, bottom: 8),
                                decoration: const BoxDecoration(
                                  color: AppColors.hotPink,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 2.5,
                          width: selected ? 20 : 0,
                          color: AppColors.hotPink,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // ── Tab body ────────────────────────────────────────
          Expanded(child: _buildTabBody()),

          // ── Bottom input (home indicator + keyboard) ────────
          AnimatedPadding(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: keyboardBottom),
            child: SafeArea(
              top: false,
              // When keyboard is open, home-indicator inset is already covered
              // by viewInsets; avoid double bottom gap.
              bottom: keyboardBottom == 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _showEmojiPicker,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFDDDDDD)),
                        ),
                        child: const Icon(
                          Icons.emoji_emotions_outlined,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextField(
                          controller: _chatCtrl,
                          focusNode: _chatFocus,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendChat(),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: '说点什么...',
                            hintStyle: TextStyle(
                              color: AppColors.tabInactive,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _sendChat,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.hotPink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBody() {
    switch (_tab) {
      case 0:
        return _buildPlaza();
      case 1:
        return _buildPrivateChat();
      case 2:
        return _buildGroup();
      case 3:
        return _buildActivity();
      case 4:
        return _buildMatchStatus();
      case 5:
        return _buildRank();
      case 6:
        return _buildPreview();
      default:
        return _buildPlaza();
    }
  }

  Widget _buildPlaza() {
    return ListView(
      controller: _chatScroll,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      children: [
        // Promo card
        GestureDetector(
          onTap: () => showAppSnack(context, '主播推荐活动（演示）'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF6A1B9A), Color(0xFF880E4F)],
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          stream.color0.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.sports_soccer,
                      color: Colors.white24,
                      size: 64,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '主播特别推荐',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.hotPink,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '点击注册',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '立刻注册上车！财路大开，势不可挡！一路开挂，横扫全场！vip群各路大神经验火热...',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Chat messages
        for (final m in _messages) _buildChatBubble(m),
      ],
    );
  }

  Widget _buildChatBubble(_ChatMsg m) {
    if (m.isSystem) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          m.text,
          style: const TextStyle(color: AppColors.tabInactive, fontSize: 12),
        ),
      );
    }

    if (m.isWelcome) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '👏 欢迎',
                style: TextStyle(
                  color: AppColors.hotPink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            _LevelBadge(level: m.level, color: _levelColor(m.level)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '${m.user} ${m.text}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFFF9800),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (m.isLink) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: m.text));
            showAppSnack(context, '链接已复制');
          },
          child: Text(
            m.text,
            style: const TextStyle(
              color: Color(0xFFFF9800),
              fontSize: 13,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: m.isSelf
            ? AppColors.primaryPurple.withValues(alpha: 0.08)
            : const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LevelBadge(level: m.level, color: _levelColor(m.level)),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${m.user}：',
                    style: TextStyle(
                      color: m.isGift
                          ? AppColors.fireOrange
                          : m.isSelf
                              ? AppColors.hotPink
                              : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: m.text,
                    style: TextStyle(
                      color: m.isGift
                          ? const Color(0xFFE65100)
                          : AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivateChat() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _PrivateBubble(isHost: true, text: '欢迎来到直播间，有问题随时私聊我~'),
        _PrivateBubble(isHost: false, text: '主播这场怎么看？'),
        _PrivateBubble(isHost: true, text: '客队控球高但效率一般，看好主队反击'),
        _PrivateBubble(isHost: false, text: '好的，谢谢！'),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '私聊仅主播可见 · 文明交流',
            style: TextStyle(
              color: AppColors.tabInactive,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroup() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final g in [
          ('世界杯观赛群', '1280 人', '刚：今晚法国稳了'),
          ('挪超粉丝团', '356 人', '刚：角球大战'),
          ('竞彩交流群', '890 人', '2分钟前：大球走起'),
        ])
          ListTile(
            onTap: () => showAppSnack(context, '已进入 ${g.$1}（演示）'),
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryPurple.withValues(alpha: 0.15),
              child: const Icon(Icons.groups, color: AppColors.primaryPurple),
            ),
            title: Text(g.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${g.$2} · ${g.$3}'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
          ),
      ],
    );
  }

  Widget _buildActivity() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final a in [
          ('竞猜赢积分', '预测本场比分，猜中送 100 积分', Icons.emoji_events),
          ('观看领奖', '连续观看 15 分钟领金币', Icons.live_tv),
          ('分享有礼', '分享直播间给好友得抽奖次数', Icons.share),
        ])
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            color: const Color(0xFFF8F5FF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(a.$3, color: AppColors.primaryPurple, size: 28),
              title: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(a.$2),
              trailing: FilledButton(
                onPressed: () {
                  if (a.$1.contains('竞猜')) {
                    userStore.addBet(
                      match: '${stream.homeTeam} vs ${stream.awayTeam}',
                      prediction: '主胜',
                      odds: 1.85,
                      stake: 20,
                    );
                    showAppSnack(context, '已参与竞猜 -20 积分');
                  } else if (a.$1.contains('分享')) {
                    _share();
                  } else {
                    showAppSnack(context, '继续观看即可领取');
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.hotPink,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('参与', style: TextStyle(fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMatchStatus() {
    final events = [
      ("0'", '比赛开始', Icons.sports_soccer),
      ("12'", '${stream.homeTeam} 射门偏出', Icons.sports),
      ("23'", '${stream.awayTeam} 黄牌', Icons.style),
      ("31'", '进球！${stream.homeTeam} 1-0', Icons.sports_score),
      ("45'", '半场结束', Icons.timer),
      ("58'", '${stream.awayTeam} 角球', Icons.flag),
      ("67'", '换人 · ${stream.homeTeam}', Icons.swap_horiz),
      ("74'", '进球！${stream.awayTeam} 1-1', Icons.sports_score),
      (_matchMinute, '比赛进行中', Icons.live_tv),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: events.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$_homeScore  -  $_awayScore',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text('${stream.homeTeam}  vs  ${stream.awayTeam}'),
                const SizedBox(height: 8),
                Text(
                  '角球 $_homeCorners-$_awayCorners · 黄牌 $_homeYellow-$_awayYellow · 红牌 $_homeRed-$_awayRed',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '控球率 $_homePoss% - $_awayPoss%',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }
        final e = events[i - 1];
        final isNow = i == events.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  e.$1,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: isNow ? AppColors.hotPink : AppColors.textSecondary,
                  ),
                ),
              ),
              Icon(e.$3, size: 18, color: AppColors.primaryPurple),
              const SizedBox(width: 8),
              Expanded(child: Text(e.$2, style: const TextStyle(fontSize: 13))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRank() {
    final ranks = [
      ('金牌粉丝', 128800),
      ('夜猫子', 86500),
      ('金球先生', 64200),
      ('球迷001', 32100),
      (userStore.profile.nickname, 1200),
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: ranks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final r = ranks[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Text(
                '${i + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: i < 3 ? AppColors.fireOrange : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Text(
                '${r.$2} 贡献',
                style: const TextStyle(color: Color(0xFFFFB300), fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreview() {
    final previews = [
      ('明天 03:00', '英格兰 vs 阿根廷', '世界杯'),
      ('明天 06:00', '巴西 vs 德国', '世界杯'),
      ('后天 10:30', '湖人 vs 勇士', 'NBA'),
      ('本周五 18:00', 'T1 vs KT', '电竞'),
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: previews.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final p = previews[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.$2,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.$3} · ${p.$1}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () {
                  final id = 'preview_$i';
                  final now = userStore.toggleMatchReserve(id);
                  showAppSnack(context, now ? '已预约开播提醒' : '已取消预约');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.hotPink,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                  userStore.isMatchReserved('preview_$i') ? '已预约' : '预约',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Small widgets ─────────────────────────────────────────────

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color ?? AppColors.textPrimary),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color ?? AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, required this.color});

  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: 10, color: color),
          const SizedBox(width: 1),
          Text(
            'Lv.$level',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivateBubble extends StatelessWidget {
  const _PrivateBubble({required this.isHost, required this.text});

  final bool isHost;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isHost ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.72,
        ),
        decoration: BoxDecoration(
          color: isHost ? const Color(0xFFF0F0F2) : AppColors.primaryPurple,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isHost ? AppColors.textPrimary : Colors.white,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}


