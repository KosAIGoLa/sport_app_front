// Centralized Chinese UI copy. Keep business logic out of this file — it
// should only contain human-readable strings.

class AppStrings {
  AppStrings._();

  // ---------------------------------------------------------------------------
  // Common
  // ---------------------------------------------------------------------------
  static const String noMoreData = '没有更多数据';
  static const String gotIt = '我知道了';

  // ---------------------------------------------------------------------------
  // Sports
  // ---------------------------------------------------------------------------
  static const String football = '足球';
  static const String basketball = '篮球';
  static const String esports = '电竞';

  // ---------------------------------------------------------------------------
  // Filters / chips
  // ---------------------------------------------------------------------------
  static const String all = '全部';
  static const String worldCup = '世界杯';
  static const String nba = 'NBA';
  static const String ufc = 'UFC';

  // ---------------------------------------------------------------------------
  // Home quick nav
  // ---------------------------------------------------------------------------
  static const String hotRecommend = '热门推荐';
  static const String todayMatches = '今日赛事';
  static const String worldCup2026 = '2026 世界杯';
  static const String hotReservation = '热门赛事预约';
  static const String today = '今日';
  static String worldCupBookingCount(int count) =>
      '小组赛火热进行 · $count 场可预约';
  static const String worldCupBookingHint = '小组赛火热进行 · 预约不错过';
  static String hotBookingCount(int count) => '精选焦点对决 · $count 场待预约';
  static const String hotBookingHint = '精选焦点对决 · 一键预约提醒';

  // ---------------------------------------------------------------------------
  // Home banner CTA
  // ---------------------------------------------------------------------------
  static const String watchNow = '去观看';
  static const String enterZone = '进专区';
  static const String claimWelfare = '领福利';
  static const String watchLive = '看直播';
  static const String viewDetails = '查看';

  // ---------------------------------------------------------------------------
  // Matches page
  // ---------------------------------------------------------------------------
  static const String eventsTitle = '赛事';
  static const String noEvents = '暂无赛事';
  static const String liveNowShort = '直播中';
  static const String tapForMatchDetails = '点击查看赛况详情';

  // ---------------------------------------------------------------------------
  // Match detail
  // ---------------------------------------------------------------------------
  static const String pending = '待定';
  static const String finished = '完场';
  static const String firstHalf = '上半场';
  static const String secondHalf = '下半场';
  static const String matchLinkCopied = '赛事链接已复制';
  static const String matchShared = '已分享（演示）';
  static const String reminderAdded = '已加入赛程提醒';
  static const String reminderCancelled = '已取消提醒';
  static const String matchSituation = '赛况';
  static const String matchLive = '直播';
  static const String matchLineup = '阵容';
  static const String eventLive = '事件直播';
  static const String pointsTable = '积分榜';
  static const String matchPreview = '前瞻分析';
  static const String noVenueInfo = '暂无比赛场地信息';

  // Standings table headers
  static const String rankHeader = '#';
  static const String teamHeader = '球队';
  static const String matchesHeader = '赛';
  static const String winsHeader = '胜';
  static const String drawsHeader = '平';
  static const String lossesHeader = '负';
  static const String pointsHeader = '积分';

  static const String matchStart = '随着主裁判一声哨响，上半场比赛开始';
  static const String matchNotStarted = '比赛尚未开始，请关注开赛提醒';
  static String firstCorner(String home) => '18分钟，$home获得本场第1个角球';
  static String secondCorner(String home) => '第2个角球 - ($home)';
  static String firstYellowCard(String home) =>
      '第1张黄牌，裁判出示了本场比赛的第一张黄牌，给了($home)';
  static String goalEvent(String team, int homeScore, int awayScore) =>
      '$team 取得进球！当前 $homeScore-$awayScore';
  static String halfTime(int homeScore, int awayScore) =>
      '半场结束 $homeScore-$awayScore';
  static const String demoTeamA = '示例队A';
  static const String demoTeamB = '示例队B';
  static const String leagueLabel = '联赛：';
  static const String kickoffLabel = '开球：';
  static const String previewAnalysis = '前瞻分析';
  static const String homeAdvantage = '略占优势';
  static const String homeDisadvantage = '稍显低迷';
  static const String awayStrong = '火力全开';
  static const String awayWeak = '需提防防守漏洞';
  static String previewText(
    String home,
    String away,
    int homeScore,
    int awayScore,
  ) {
    final homeForm = homeScore >= awayScore ? homeAdvantage : homeDisadvantage;
    final awayForm = awayScore > homeScore ? awayStrong : awayWeak;
    return '$home近期状态$homeForm，$away客场作战$awayForm。本场预计控球较为胶着，关注定位球机会。';
  }

  static const String hosts = '本场主播';
  static const String noHosts = '暂无本场主播';
  static const String moreLive = '更多直播';

  // Event legend
  static const String goal = '进球';
  static const String penalty = '点球';
  static const String substitution = '换人';
  static const String redCard = '红牌';
  static const String yellowCard = '黄牌';
  static const String cornerKick = '角球';
  static const String secondYellow = '两黄罚下';
  static const String injured = '受伤';
  static const String kickoff = '开球';
  static const String ownGoal = '乌龙球';

  // Gift names
  static const String flower = '鲜花';
  static const String footballGift = '足球';
  static const String like = '点赞';
  static const String rocket = '火箭';
  static const String trophy = '奖杯';
  static const String sportsCar = '跑车';
  static const String yacht = '游艇';
  static const String castle = '城堡';

  // Player positions
  static const String goalkeeper = '门将';
  static const String defender = '后卫';
  static const String midfielder = '中场';
  static const String forward = '前锋';
  static const String lineupPending = '阵容待公布';

  // Stats labels
  static const String shotsOnTarget = '射正';
  static const String shotsOffTarget = '射偏';
  static const String attacks = '进攻';
  static const String dangerousAttacks = '危险进攻';
  static const String possession = '控球率';

  // ---------------------------------------------------------------------------
  // Live detail
  // ---------------------------------------------------------------------------
  static const String shareLive = '分享直播';
  static const String weChatFriend = '微信好友';
  static const String moments = '朋友圈';
  static const String weChat = '微信';
  static const String momentsResult = '朋友圈';
  static const String linkCopied = '链接已复制';
  static const String unfollow = '取消关注';
  static String unfollowConfirm(String host) => '确定取消关注 $host 吗？';
  static const String unfollowed = '已取消关注';
  static const String followSuccess = '关注成功';
  static String followSystemMsg(String host) => '你关注了主播 $host';
  static const String system = '系统';
  static String welcomeToRoom(String nickname) => '欢迎 $nickname 进入直播间';
  static const String checkedInToday = '今日已签到';
  static const String checkInSuccessPoints = '签到成功，积分 +10';
  static const String checkInSuccess = '签到成功 +10 积分';
  static const String sendGift = '送礼物';
  static String coinsLabel(int coins) => '金币 $coins';
  static const String insufficientCoins = '金币不足，请先充值';
  static String sentGift(String giftName, int count) => '送出了 $giftName x$count';
  static String giftSuccess(int total) => '赠送成功 -$total 币';
  static String sendGiftButton(int total) => '赠送 $total';

  // Live detail tabs
  static const String square = '广场';
  static const String hostPrivateChat = '主播私聊';
  static const String groupChat = '群组';
  static const String activity = '活动';
  static const String matchSituationTab = '赛况';
  static const String leaderboard = '排行榜';
  static const String livePreview = '直播预告';

  // Live player
  static const String playbackFailed = '播放失败';
  static const String retry = '重试';
  static const String flvXigua = 'FLV·西瓜';
  static const String hlsAesXigua = 'HLS·AES·西瓜';
  static const String hlsXigua = 'HLS·西瓜';
  static const String mp4Xigua = 'MP4·西瓜';
  static const String xigua = '西瓜';
  static const String xiguaHostTimeout = '西瓜播放器宿主页加载超时';

  // Player / live actions
  static const String unfavorite = '取消收藏';
  static const String favorite = '收藏';
  static const String favorited = '已收藏';
  static const String unfavorited = '已取消收藏';
  static const String qualityLabel = '清晰度';
  static String qualityCurrent(String quality) => '清晰度（$quality）';
  static const String danmakuOff = '关闭弹幕';
  static const String danmakuOn = '开启弹幕';
  static const String danmakuEnabled = '弹幕已开启';
  static const String danmakuDisabled = '弹幕已关闭';
  static const String hidePip = '隐藏主播小窗';
  static const String showPip = '显示主播小窗';
  static const String report = '举报';
  static const String reportSubmitted = '举报已提交';
  static const String routeProtocol = '线路 / 协议';
  static const String flvLowLatency = 'HTTP-FLV 低延迟';
  static const String hlsEncrypted = 'HLS 加密直播 (AES)';
  static const String hlsStandard = 'HLS / m3u8';
  static String switchedTo(String protocol) => '已切换至 $protocol';
  static const String qualitySmooth = '流畅';
  static const String qualitySD = '标清';
  static const String qualityHD = '高清';
  static const String qualityUHD = '超清';
  static String qualitySwitched(String quality) =>
      '清晰度：$quality（多码率时切换 CDN 档位）';
  static String playbackError(String error) => '播放异常：$error';
  static String sentGiftAnimation(String name) => '送出 $name';
  static const String enterRoom = '进入直播间';

  // ---------------------------------------------------------------------------
  // Profile / user store
  // ---------------------------------------------------------------------------
  static const String defaultNickname = '体育达人';
  static const String defaultBio = '热爱足球与电竞的体育迷';
  static const String defaultGender = '男';
  static const String defaultRegion = '上海';
  static const String justNow = '刚刚';
  static const String hostSubtitle = '直播主播';

  // Daily tasks
  static const String taskCheckIn = '每日签到';
  static const String taskCheckInDesc = '打开 App 完成签到';
  static const String taskWatchLive = '观看直播';
  static const String taskWatchLiveDesc = '累计观看直播 30 分钟';
  static const String taskSendDanmaku = '发送弹幕';
  static const String taskSendDanmakuDesc = '在直播间发送 3 条弹幕';
  static const String taskShareLive = '分享直播';
  static const String taskShareLiveDesc = '分享任意一场直播';
  static const String taskFollowHost = '关注主播';
  static const String taskFollowHostDesc = '关注 1 位新主播';
  static const String taskCommunity = '社区互动';
  static const String taskCommunityDesc = '在社区点赞或评论';

  // Point / wallet records
  static const String pointCheckIn = '每日签到';
  static const String pointWatchReward = '观看直播奖励';
  static const String pointBetWin = '竞猜获胜';
  static const String pointRedeemGift = '兑换礼品';
  static const String pointNewUser = '新用户奖励';

  // Profile page
  static const String settings = '设置';
  static const String following = '关注';
  static const String followers = '粉丝';
  static const String likes = '获赞';
  static const String points = '积分';
  static const String watchHistory = '观看历史';
  static String minutesAgo(int minutes) => '$minutes 分钟前';
  static String hoursAgo(int hours) => '$hours 小时前';
  static const String yesterday = '昨天';
  static String daysAgo(int days) => '$days 天前';
  static const String clearHistory = '清空历史';
  static const String clearHistoryConfirm = '确定清空全部观看记录吗？';
  static const String clear = '清空';
  static const String historyCleared = '观看历史已清空';
  static const String noHistory = '暂无观看记录';
  static const String recordDeleted = '已删除记录';

  static const String myFavorites = '我的收藏';
  static String myFavoritesTitle(int count) => '我的收藏 ($count)';
  static const String noFavoritesYet = '还没有收藏的直播';
  static const String favoriteRemoved = '已取消收藏';
  static const String myGifts = '我的礼物';
  static const String receivedGifts = '收到礼物';
  static const String totalValue = '总价值';
  static const String totalQuantity = '总数量';
  static String giftKinds(int count) => '$count 种';
  static String coinsValue(int coins) => '$coins 币';
  static const String noGiftsYet = '还没有收到礼物';
  static String giftFrom(String from, String time) => '来自 $from · $time';
  static String quantity(int count) => '数量：$count';
  static String sender(String from) => '赠送者：$from';
  static String giftTime(String time) => '时间：$time';
  static String unitPrice(int price) => '单价：$price 币';
  static String giftTotal(int total) => '合计：$total 币';

  static const String dailyTasks = '每日任务';
  static const String myBets = '我的竞猜';
  static const String wallet = '钱包';
  static const String helpFeedback = '帮助与反馈';
  static const String aboutUs = '关于我们';

  // Help page
  static const String commonQuestions = '常见问题';
  static const String feedback = '意见反馈';
  static const String feedbackPrompt = '请描述你遇到的问题或建议';
  static const String feedbackHint =
      '例如：直播卡顿、页面显示异常、功能建议…';
  static const String feedbackEmpty = '请填写反馈内容';
  static const String feedbackTooShort = '反馈内容至少 5 个字';
  static const String feedbackSubmitted = '反馈已提交，感谢你的意见！';
  static const String submitFeedback = '提交反馈';
  static const String customerServiceEmail = '客服邮箱';
  static const String emailValue = 'support@sport.demo';
  static const String customerServiceHotline = '客服热线';
  static const String hotlineValue = '400-888-6666（工作日 9:00-18:00）';

  // FAQ
  static const String faqWatchLiveQuestion = '如何观看直播？';
  static const String faqWatchLiveAnswer =
      '在「直播」页选择感兴趣的比赛或主播卡片，点击进入直播间即可观看。支持搜索主播/直播名称。';
  static const String faqFollowHostQuestion = '如何关注主播？';
  static const String faqFollowHostAnswer =
      '进入直播间后点击右上角「关注」按钮，也可在「我的-关注」中管理关注列表。';
  static const String faqDailyTaskQuestion = '每日任务如何领取？';
  static const String faqDailyTaskAnswer =
      '完成任务条件后，在「我的-每日任务」中点击「领取」即可获得积分奖励。';
  static const String faqPointsCoinsQuestion = '积分和金币有什么区别？';
  static const String faqPointsCoinsAnswer =
      '积分通过任务、竞猜等获得，可兑换金币；金币用于直播间礼物等消费，可通过充值或兑换获得。';
  static const String faqBetRefundQuestion = '竞猜失败会退还积分吗？';
  static const String faqBetRefundAnswer =
      '竞猜投注后积分立即扣除。若竞猜成功按赔率返还；失败则不退还投注积分。';
  static const String faqContactQuestion = '如何联系客服？';
  static const String faqContactAnswer =
      '可在本页「意见反馈」提交问题，我们会在 1-2 个工作日内回复。也可发送邮件至 support@sport.demo。';

  // About page
  static const String appName = '体育直播';
  static const String aboutAppDescription =
      '体育直播是一款面向体育爱好者的赛事直播与社区应用，'
      '覆盖足球、篮球、电竞等多种赛事，提供直播观看、赛程查询、'
      '竞猜互动与社区交流等功能。';
  static const String userAgreement = '用户协议';
  static const String privacyPolicy = '隐私政策';
  static const String openSourceLicense = '开源许可';
  static const String copyright = '© 2026 体育直播 Demo\nAll Rights Reserved';
  static const String userAgreementText = '''用户协议

欢迎使用「体育直播」应用。在使用本应用前，请仔细阅读本协议。

1. 服务说明
本应用提供体育赛事相关的直播展示、赛程信息、社区交流等功能。演示版本中的数据均为模拟数据。

2. 账号规范
用户应妥善保管账号信息，不得利用本应用从事违法违规活动。

3. 内容规范
用户在直播间、社区发布的内容应遵守法律法规及公序良俗。

4. 知识产权
本应用的界面设计、文案、商标等均受法律保护。

5. 免责声明
演示版本不提供真实支付与直播服务，相关功能仅供界面与交互演示。

6. 协议变更
我们保留适时修改本协议的权利，修改后将在应用内公示。
''';
  static const String privacyPolicyText = '''隐私政策

我们重视你的隐私。本政策说明演示版如何处理信息。

1. 信息收集
演示版在本地模拟用户资料、观看历史、任务进度等，默认不上传至服务器。

2. 信息使用
本地数据仅用于展示个人中心、任务、钱包等功能演示。

3. 信息共享
演示版不会向第三方共享你的个人信息。

4. 数据存储
数据保存在应用运行内存中，卸载或重启后可能重置为默认 mock 状态。

5. 权限说明
如未来接入真实直播，可能申请网络、存储等权限，届时会单独说明用途。

6. 联系我们
如有隐私相关问题，请通过「帮助与反馈」联系我们。
''';

  // Settings page
  static const String messageNotification = '消息通知';
  static const String pushNotification = '推送通知';
  static const String pushNotificationDesc = '接收系统与活动推送';
  static const String matchReminder = '比赛提醒';
  static const String matchReminderDesc = '关注的比赛开赛前通知';
  static const String hostLiveReminder = '主播开播提醒';
  static const String hostLiveReminderDesc = '关注主播开播时通知';
  static const String playbackDisplay = '播放与显示';
  static const String autoPlay = '自动播放';
  static const String autoPlayDesc = '进入直播间自动开始播放';
  static const String darkMode = '深色模式';
  static const String darkModeDesc = '演示开关，暂不影响全局主题';
  static const String darkModeEnabled = '已开启深色模式（演示）';
  static const String darkModeDisabled = '已关闭深色模式';
  static const String general = '通用';
  static const String clearCache = '清除缓存';
  static const String clearCacheDesc = '清理临时图片与播放缓存';
  static const String clearCacheConfirm = '确定清除本地缓存吗？不会删除账号数据。';
  static const String cacheCleared = '缓存已清除（约 12.6 MB）';
  static const String checkUpdate = '检查更新';
  static const String currentVersion = '当前版本 1.0.0';
  static const String checkingUpdate = '正在检查更新...';
  static const String alreadyLatestVersion = '已是最新版本 1.0.0';
  static const String accountSecurity = '账号安全';
  static const String phoneBound = '已绑定手机 138****8888';
  static const String logout = '退出登录';
  static const String logoutConfirm = '确定退出当前账号吗？本地数据将保留。';
  static const String logoutConfirmButton = '退出';
  static const String loggedOut = '已退出登录（演示）';

  // Daily tasks page
  static const String dailyTasksProgress = '今日进度';
  static String tasksClaimed(int claimed, int total) => '$claimed / $total 已领取';
  static String allTasksReward(int totalReward, int points) =>
      '全部完成可领 $totalReward 积分 · 当前 $points 分';
  static String rewardPoints(int reward) => '+$reward 积分';
  static const String claimed = '已领取';
  static String claimSuccess(int reward) => '领取成功 +$reward 积分';
  static const String claim = '领取';
  static const String checkInAndClaim = '签到成功，请领取奖励';
  static String taskProgress(int delta) => '任务进度 +$delta';
  static const String checkIn = '签到';
  static const String goComplete = '去完成';

  // Edit profile page
  static const String editProfile = '编辑资料';
  static const String save = '保存';
  static const String nicknameEmpty = '昵称不能为空';
  static const String nicknameTooLong = '昵称最多 16 个字符';
  static const String profileSaved = '资料已保存';
  static const String avatarUploadDemo = '头像上传功能演示：已选择默认头像';
  static const String nicknameLabel = '昵称';
  static const String nicknameHint = '请输入昵称';
  static const String bioLabel = '个性签名';
  static const String bioHint = '介绍一下自己';
  static const String genderLabel = '性别';
  static const String male = '男';
  static const String female = '女';
  static const String secret = '保密';
  static const String regionLabel = '地区';
  static const String regionOther = '其他';
  static const List<String> regions = [
    '北京',
    '上海',
    '广州',
    '深圳',
    '杭州',
    '成都',
    '其他',
  ];

  static const String txRecharge = '充值';
  static String txBuyGift(String name) => '购买礼物-$name';
  static const String txBetReturn = '竞猜返还';
  static const String txWithdraw = '提现';
  static String txBuyCoins(int amount) => '购买金币 x$amount';
  static const String txExchangeCoins = '积分兑换金币';
  static String txSendGift(String name, int count) => '赠送礼物-$name x$count';
  static const String txBet = '竞猜投注';

  // ---------------------------------------------------------------------------
  // Relations / likes / points page
  // ---------------------------------------------------------------------------
  static String followingTitle(int count) => '关注 ($count)';
  static String followersTitle(int count) => '粉丝 ($count)';
  static const String noFollowingYet = '还没有关注任何人';
  static const String noFollowersYet = '还没有粉丝';
  static String unfollowConfirmName(String name) => '确定取消关注 $name 吗？';
  static String unfollowedName(String name) => '已取消关注 $name';
  static String followedName(String name) => '已关注 $name';
  static const String followed = '已关注';
  static const String followBack = '回关';
  static const String likesTitle = '获赞';
  static const String totalLikes = '累计获赞';
  static String likedYourPost(String name, String action, String time) =>
      '$name $action $time';
  static const String myPoints = '我的积分';
  static const String currentPoints = '当前积分';
  static const String exchangeRule = '积分不足，满 100 可兑换 50 金币';
  static const String exchangedPointsToCoins = '已用 100 积分兑换 50 金币';
  static const String exchangeButton = '100积分 → 50金币';
  static const String pointsDetail = '积分明细';

  // ---------------------------------------------------------------------------
  // App
  // ---------------------------------------------------------------------------
  static const String appTitle = '体育直播';
  static const String searchHint = '搜索主播/直播';

  // ---------------------------------------------------------------------------
  // Bottom navigation / main shell
  // ---------------------------------------------------------------------------
  static const String navLive = '直播';
  static const String navMatches = '赛事';
  static const String navNotifications = '通知';
  static const String navCommunity = '社区';
  static const String navProfile = '我的';

  // ---------------------------------------------------------------------------
  // Community page
  // ---------------------------------------------------------------------------
  static const String community = '社区';
  static const String worldCupPreview = '世界杯前瞻';
  static const String worldCupPreviewDesc =
      '西班牙本届大赛状态火热，沙特能否再爆冷？';
  static const String worldCupPreviewMeta = '128 评论 · 2.3k 赞';
  static const String esportsZone = '电竞区';
  static const String esportsZoneDesc = 'T1 决赛夜，你更看好谁？投票走起';
  static const String esportsZoneMeta = '89 评论 · 1.1k 赞';
  static const String footballHighlights = '足球集锦';
  static const String footballHighlightsDesc =
      '本周五大联赛十佳球，你的第一名是？';
  static const String footballHighlightsMeta = '56 评论 · 980 赞';
  static const String basketballChat = '篮球闲聊';
  static const String basketballChatDesc =
      '湖人客场挑战勇士，紫金军团能否取胜';
  static const String basketballChatMeta = '201 评论 · 3.4k 赞';

  // Community detail page
  static const String discussionDetail = '讨论详情';
  static const String commentPublished = '评论已发布';
  static const String hotList = '热榜';
  static String readsCount(int count) => '${_formatCount(count)} 阅读';
  static String relatedMatch(String hint) => '相关赛事：$hint';
  static const String share = '分享';
  static const String discussionArea = '讨论区';
  static String repliesCount(int count) => '$count 条回复';
  static const String pinned = '置顶';
  static const String likeSuccess = '点赞成功';
  static const String postCommentHint = '发表你的观点…';

  static String _formatCount(int count) {
    if (count >= 10000) {
      final w = count / 10000;
      return '${w.toStringAsFixed(w.truncateToDouble() == w ? 0 : 1)}w';
    }
    if (count >= 1000) {
      final k = count / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return '$count';
  }

  // ---------------------------------------------------------------------------
  // Wallet page
  // ---------------------------------------------------------------------------
  static const String walletTitle = '钱包';
  static const String balanceLabel = '余额（元）';
  static String coinsLabelWallet(int coins) => '金币：$coins';
  static const String recharge = '充值';
  static const String withdraw = '提现';
  static const String coinPackages = '金币套餐';
  static const String hotSale = '热销';
  static const String greatValue = '超值';
  static const String transactionHistory = '交易记录';
  static const String selectRechargeAmount = '选择充值金额';
  static String rechargeSuccess(int amount) => '充值成功 ¥$amount';
  static const String withdrawTitle = '提现';
  static String withdrawableBalance(double balance) =>
      '可提现余额：¥${balance.toStringAsFixed(2)}';
  static const String withdrawAmountLabel = '提现金额';
  static const String cancel = '取消';
  static const String invalidAmount = '请输入有效金额';
  static const String insufficientBalance = '余额不足';
  static String withdrawSubmitted(double amount) =>
      '提现申请已提交 ¥${amount.toStringAsFixed(2)}';
  static const String confirm = '确认';
  static const String rechargeFirst = '余额不足，请先充值';
  static const String buyCoinsTitle = '购买金币';
  static String buyCoinsConfirm(int price, int coins) =>
      '确认花费 ¥$price 购买 $coins 金币？';
  static const String buy = '购买';
  static String buyCoinsSuccess(int coins) => '购买成功 +$coins 金币';

  // ---------------------------------------------------------------------------
  // Bets page
  // ---------------------------------------------------------------------------
  static const String myBetsTitle = '我的竞猜';
  static const String startNewBet = '发起竞猜';
  static const String pointsBalance = '积分余额';
  static const String inProgress = '进行中';
  static const String hit = '已命中';
  static const String noBetsYet = '还没有竞猜记录';
  static String predictionWithOdds(String prediction, double odds) =>
      '预测：$prediction  ·  赔率 ${odds.toStringAsFixed(2)}';
  static String stakePoints(int stake) => '投注 $stake 积分';
  static String winPoints(int amount) => '赢得 $amount';
  static const String notHit = '未中';
  static String expectedWin(int amount) => '预计可得 $amount';
  static const String availablePoints = '可用积分：';
  static const String selectMatch = '选择比赛';
  static String predictionOdds(String prediction, double odds) =>
      '预测：$prediction · 赔率 $odds';
  static const String stakeInputLabel = '投注积分';
  static const String invalidStake = '请输入有效投注积分';
  static const String insufficientPoints = '积分不足';
  static const String betSubmitted = '竞猜已提交';
  static const String confirmBet = '确认投注';

  // ---------------------------------------------------------------------------
  // Live page
  // ---------------------------------------------------------------------------
  static const String noUpcomingMatches = '暂无待预约赛事';
  static const String reserve = '预约';
  static const String reserved = '已约';
  static String reservedMatch(String home, String away) => '已预约 $home vs $away';
  static const String cancelReservation = '已取消预约';
  static const String inProgressTitle = '正在进行';
  static const String upcomingAndBooking = '即将开始 / 可预约';
  static const String reserveSuccess = '预约成功，开赛前将提醒你';
  static const String reservedFull = '已预约';
  static const String liveNow = '正在直播';
  static const String hotHosts = '热门主播';
  static const String liveBadge = 'LIVE';
  static const String shareHomeTitle = '分享体育直播';
  static const String copyLink = '复制链接';
  static const String shareToFriend = '分享给好友';
  static const String friend = '好友';
  static const String homeLinkCopied = '首页链接已复制';
  static String sharedTo(String name) => '已分享给$name（演示）';
  static const String noWorldCupUpcoming = '暂无世界杯可预约赛事';
  static const String noHotUpcoming = '暂无热门可预约赛事';
  static const String enteredEsportsZone = '已进入电竞专区';

  // ---------------------------------------------------------------------------
  // Stream category labels (top tabs)
  // ---------------------------------------------------------------------------
  static const String schedule = '赛程';
  static const String recommend = '推荐';
  static const String host = '主播';
  static const String blockchain = '区块链';

  // ---------------------------------------------------------------------------
  // Schedule match status
  // ---------------------------------------------------------------------------
  static const String statusLive = '直播中';
  static const String statusInProgress = '进行中';
  static const String statusUpcoming = '未开始';
  static const String statusFinished = '已结束';
}
