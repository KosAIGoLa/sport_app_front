import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../core/app_strings.dart';
import '../data/mock_data.dart';
import '../data/user_store.dart';
import '../models/live_stream.dart';
import '../models/match_live_update.dart';
import '../services/websocket/match_live_service.dart';
import '../theme/app_theme.dart';
import '../widgets/live_stream_card.dart';
import '../widgets/profile_scaffold.dart';
import 'live_detail_page.dart';

/// 赛程列表进入的赛事详情（对齐 img10 赛况 / img11 直播 / img12 阵容）
class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({super.key, required this.match});

  final ScheduleMatch match;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  final _tab = ValueNotifier<int>(0); // 0 赛况 1 直播 2 阵容
  final _subTab = ValueNotifier<int>(0); // 0 事件直播 1 积分榜 2 前瞻分析
  final _liveHomeScore = ValueNotifier<int>(0);
  final _liveAwayScore = ValueNotifier<int>(0);
  final _liveTime = ValueNotifier<String>('');
  final _livePeriod = ValueNotifier<String>('');
  late final MatchLiveService _liveService;
  late final List<(String, String)> _stats;
  late final List<_MatchEvent> _events;
  late final String _periodLabel;
  late final String _firstHalf;
  late final String _secondHalf;
  late final List<LiveStream> _liveHosts;
  late final List<LiveStream> _liveOthers;
  final List<_MatchEvent> _liveEvents = [];

  @override
  void initState() {
    super.initState();
    _stats = _statsFor(widget.match);
    _events = _eventsFor(widget.match);
    _periodLabel = _computePeriodLabel(widget.match);
    _firstHalf = _computeFirstHalf(widget.match);
    _secondHalf = _computeSecondHalf(widget.match);
    _liveHomeScore.value = widget.match.homeScore;
    _liveAwayScore.value = widget.match.awayScore;
    _liveTime.value = widget.match.time;
    _livePeriod.value = _periodLabel;

    final sorted = List.of(MockData.streams)
      ..sort((a, b) => b.viewers.compareTo(a.viewers));
    _liveHosts = sorted.take(2).toList();
    _liveOthers = sorted.skip(2).take(8).toList();

    _liveService = MatchLiveService(
      matchId: widget.match.id,
      baseUrl: AppConfig.wsBaseUrl,
    );
    _liveService.scoreUpdates.listen(_onScoreUpdate);
    _liveService.events.listen(_onEvent);
    _liveService.connect();
  }

  void _onScoreUpdate(MatchScoreUpdate score) {
    _liveHomeScore.value = score.homeScore;
    _liveAwayScore.value = score.awayScore;
    _liveTime.value = score.matchTime;
    _livePeriod.value = score.period;
  }

  void _onEvent(MatchLiveEvent event) {
    _liveEvents.add(
      _MatchEvent(
        text: '${event.time}\' ${event.text}',
        icon: event.icon,
        color: event.color,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tab.dispose();
    _subTab.dispose();
    _liveHomeScore.dispose();
    _liveAwayScore.dispose();
    _liveTime.dispose();
    _livePeriod.dispose();
    _liveService.dispose();
    super.dispose();
  }

  ScheduleMatch get m => widget.match;

  static String _computePeriodLabel(ScheduleMatch m) {
    switch (m.status) {
      case ScheduleMatchStatus.upcoming:
        return AppStrings.pending;
      case ScheduleMatchStatus.finished:
        return AppStrings.finished;
      case ScheduleMatchStatus.live:
      case ScheduleMatchStatus.inProgress:
        return m.time.compareTo('01:30') >= 0
            ? AppStrings.secondHalf
            : AppStrings.firstHalf;
    }
  }

  // Mock half scores
  static String _computeFirstHalf(ScheduleMatch m) {
    if (m.status == ScheduleMatchStatus.upcoming) return '-';
    // derive from total for demo
    final h = (m.homeScore / 2).floor();
    final a = (m.awayScore / 2).floor();
    if (m.homeScore == 0 && m.awayScore == 0) return '-';
    return '$h-$a';
  }

  static String _computeSecondHalf(ScheduleMatch m) {
    if (m.status == ScheduleMatchStatus.upcoming) return '-';
    if (m.homeScore == 0 && m.awayScore == 0) return '-';
    final h = m.homeScore - (m.homeScore / 2).floor();
    final a = m.awayScore - (m.awayScore / 2).floor();
    return '$h-$a';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      body: Column(
        children: [
          RepaintBoundary(child: _buildHeader(top)),
          _buildTabs(),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: _tab,
              builder: (context, tab, _) => IndexedStack(
                index: tab,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: _subTab,
                    builder: (context, subTab, _) =>
                        RepaintBoundary(child: _buildSituation(subTab)),
                  ),
                  RepaintBoundary(child: _buildLives()),
                  RepaintBoundary(child: _buildLineup()),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.link),
                    title: const Text(AppStrings.copyLink),
                    onTap: () {
                      Navigator.pop(ctx);
                      showAppSnack(context, AppStrings.matchLinkCopied);
                      userStore.onLiveShared();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.share),
                    title: const Text(AppStrings.shareToFriend),
                    onTap: () {
                      Navigator.pop(ctx);
                      showAppSnack(context, AppStrings.matchShared);
                      userStore.onLiveShared();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: AppColors.hotPink,
        child: const Icon(Icons.reply_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(double top) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: top),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF66BB6A)],
        ),
      ),
      child: Stack(
        children: [
          // Field decoration
          Positioned.fill(child: CustomPaint(painter: _GoalFieldPainter())),
          Column(
            children: [
              // Nav row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        final nav = Navigator.of(context);
                        if (nav.canPop()) nav.pop();
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(
                                  Icons.emoji_events,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  m.league,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          ValueListenableBuilder<String>(
                            valueListenable: _liveTime,
                            builder: (context, time, _) => Text(
                              time,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final reserved = userStore.toggleMatchReserve(m.id);
                        showAppSnack(
                          context,
                          reserved
                              ? AppStrings.reminderAdded
                              : AppStrings.reminderCancelled,
                        );
                      },
                      icon: ListenableBuilder(
                        listenable: userStore,
                        builder: (_, _) => Icon(
                          userStore.isMatchReserved(m.id)
                              ? Icons.event_available
                              : Icons.calendar_today_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Teams + score
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _TeamBlock(name: m.home, color: m.homeColor),
                    ),
                    Column(
                      children: [
                        ValueListenableBuilder<String>(
                          valueListenable: _livePeriod,
                          builder: (context, period, _) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              period,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _liveHomeScore,
                            _liveAwayScore,
                          ]),
                          builder: (context, _) => Text(
                            m.status == ScheduleMatchStatus.upcoming
                                ? 'VS'
                                : '${_liveHomeScore.value}  -  ${_liveAwayScore.value}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: _TeamBlock(name: m.away, color: m.awayColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    const labels = [
      AppStrings.matchSituation,
      AppStrings.matchLive,
      AppStrings.matchLineup,
    ];
    return Container(
      color: Colors.white,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => _tab.value = i,
                behavior: HitTestBehavior.opaque,
                child: ValueListenableBuilder<int>(
                  valueListenable: _tab,
                  builder: (context, tab, _) => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: tab == i
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: tab == i
                                ? AppColors.hotPink
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 2.5,
                        width: tab == i ? 28 : 0,
                        color: AppColors.hotPink,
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

  // ─── img10 赛况 ─────────────────────────────────────────────
  Widget _buildSituation(int subTab) {
    final stats = _stats;
    final events = _events;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      children: [
        // Half scores
        Row(
          children: [
            Expanded(
              child: _HalfScoreCard(
                label: AppStrings.firstHalf,
                score: _firstHalf,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HalfScoreCard(
                label: AppStrings.secondHalf,
                score: _secondHalf,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Stats grid
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final stat = stats[index];
              final col = index % 4;
              final row = index ~/ 4;
              final isLastRow = row == (stats.length / 4).ceil() - 1;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    right: col < 3
                        ? const BorderSide(color: Color(0xFFEEEEEE))
                        : BorderSide.none,
                    bottom: isLastRow
                        ? BorderSide.none
                        : const BorderSide(color: Color(0xFFEEEEEE)),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      stat.$1,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stat.$2,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.hotPink,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        // Sub tabs
        Center(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in [
                  (0, AppStrings.eventLive),
                  (1, AppStrings.pointsTable),
                  (2, AppStrings.matchPreview),
                ])
                  GestureDetector(
                    onTap: () => _subTab.value = e.$1,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: subTab == e.$1
                            ? AppColors.hotPink
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        e.$2,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: subTab == e.$1
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (subTab == 0) ...[
          const Center(
            child: Text(
              AppStrings.noVenueInfo,
              style: TextStyle(color: AppColors.tabInactive, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          // Legend
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _Legend(Icons.sports_soccer, AppStrings.goal, Colors.black87),
                _Legend(Icons.sports_soccer, AppStrings.penalty, Colors.green),
                _Legend(Icons.swap_horiz, AppStrings.substitution, Colors.blue),
                _Legend(Icons.square, AppStrings.redCard, Colors.red),
                _Legend(Icons.square, AppStrings.yellowCard, Color(0xFFFFB300)),
                _Legend(Icons.flag, AppStrings.cornerKick, Colors.green),
                _Legend(
                  Icons.square,
                  AppStrings.secondYellow,
                  Color(0xFFFF9800),
                ),
                _Legend(Icons.add_circle, AppStrings.injured, Colors.red),
                _Legend(Icons.sports, AppStrings.kickoff, Colors.grey),
                _Legend(Icons.sports_soccer, AppStrings.ownGoal, Colors.brown),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              AppStrings.matchStart,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 12),
          // Timeline (static + live)
          for (final e in [...events, ..._liveEvents]) _EventTile(event: e),
        ] else if (subTab == 1) ...[
          _StandingsCard(home: m.home, away: m.away),
        ] else ...[
          _PreviewCard(match: m),
        ],
      ],
    );
  }

  // ─── img11 直播 ─────────────────────────────────────────────
  Widget _buildLives() {
    final hosts = _liveHosts;
    final others = _liveOthers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 88),
      children: [
        const Text(
          AppStrings.hosts,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (hosts.isEmpty)
          const Text(
            AppStrings.noHosts,
            style: TextStyle(color: AppColors.textSecondary),
          )
        else
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hosts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final s = hosts[i];
                return SizedBox(
                  width: 160,
                  child: LiveStreamCard(stream: s, onTap: () => _openLive(s)),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        const Text(
          AppStrings.moreLive,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: others.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final s = others[index];
            return LiveStreamCard(stream: s, onTap: () => _openLive(s));
          },
        ),
      ],
    );
  }

  void _openLive(LiveStream stream) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => LiveDetailPage(stream: stream)));
  }

  // ─── img12 阵容 ─────────────────────────────────────────────
  Widget _buildLineup() {
    // Empty pitch for upcoming; simple formation for live
    final showPlayers = m.status != ScheduleMatchStatus.upcoming;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      children: [
        AspectRatio(
          aspectRatio: 0.72,
          child: RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF66BB6A),
                    Color(0xFF43A047),
                    Color(0xFF2E7D32),
                  ],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _PitchPainter())),
                  if (showPlayers) ...[
                    // Away formation top
                    _PlayerDot(
                      top: 0.08,
                      left: 0.5,
                      name: AppStrings.goalkeeper,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.18,
                      left: 0.2,
                      name: AppStrings.defender,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.18,
                      left: 0.4,
                      name: AppStrings.defender,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.18,
                      left: 0.6,
                      name: AppStrings.defender,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.18,
                      left: 0.8,
                      name: AppStrings.defender,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.30,
                      left: 0.3,
                      name: AppStrings.midfielder,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.30,
                      left: 0.5,
                      name: AppStrings.midfielder,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.30,
                      left: 0.7,
                      name: AppStrings.midfielder,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.40,
                      left: 0.35,
                      name: AppStrings.forward,
                      home: false,
                    ),
                    _PlayerDot(
                      top: 0.40,
                      left: 0.65,
                      name: AppStrings.forward,
                      home: false,
                    ),
                    // Home formation bottom
                    _PlayerDot(
                      top: 0.58,
                      left: 0.35,
                      name: AppStrings.forward,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.58,
                      left: 0.65,
                      name: AppStrings.forward,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.68,
                      left: 0.3,
                      name: AppStrings.midfielder,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.68,
                      left: 0.5,
                      name: AppStrings.midfielder,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.68,
                      left: 0.7,
                      name: AppStrings.midfielder,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.80,
                      left: 0.2,
                      name: AppStrings.defender,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.80,
                      left: 0.4,
                      name: AppStrings.defender,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.80,
                      left: 0.6,
                      name: AppStrings.defender,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.80,
                      left: 0.8,
                      name: AppStrings.defender,
                      home: true,
                    ),
                    _PlayerDot(
                      top: 0.90,
                      left: 0.5,
                      name: AppStrings.goalkeeper,
                      home: true,
                    ),
                  ] else
                    const Center(
                      child: Text(
                        AppStrings.lineupPending,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showPlayers) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LineupLegend(color: m.homeColor, label: m.home),
              ),
              Expanded(
                child: _LineupLegend(color: m.awayColor, label: m.away),
              ),
            ],
          ),
        ],
      ],
    );
  }

  List<(String, String)> _statsFor(ScheduleMatch m) {
    if (m.status == ScheduleMatchStatus.upcoming) {
      return const [
        (AppStrings.cornerKick, '0:0'),
        (AppStrings.yellowCard, '0:0'),
        (AppStrings.redCard, '0:0'),
        (AppStrings.penalty, '0:0'),
        (AppStrings.shotsOnTarget, '0:0'),
        (AppStrings.shotsOffTarget, '0:0'),
        (AppStrings.attacks, '0:0'),
        (AppStrings.dangerousAttacks, '0:0'),
        (AppStrings.possession, '50:50'),
      ];
    }
    // Use fixed demo stats matching img10 style
    return const [
      (AppStrings.cornerKick, '2:1'),
      (AppStrings.yellowCard, '1:1'),
      (AppStrings.redCard, '0:0'),
      (AppStrings.penalty, '0:0'),
      (AppStrings.shotsOnTarget, '2:0'),
      (AppStrings.shotsOffTarget, '3:2'),
      (AppStrings.attacks, '62:40'),
      (AppStrings.dangerousAttacks, '38:24'),
      (AppStrings.possession, '49:51'),
    ];
  }

  List<_MatchEvent> _eventsFor(ScheduleMatch m) {
    if (m.status == ScheduleMatchStatus.upcoming) {
      return [
        _MatchEvent(
          text: AppStrings.matchNotStarted,
          icon: Icons.sports,
          color: Colors.grey,
        ),
      ];
    }
    return [
      _MatchEvent(
        text: AppStrings.firstCorner(m.home),
        icon: Icons.flag,
        color: Colors.green,
      ),
      _MatchEvent(
        text: AppStrings.secondCorner(m.home),
        icon: Icons.flag,
        color: Colors.green,
      ),
      _MatchEvent(
        text: AppStrings.firstYellowCard(m.home),
        icon: Icons.square,
        color: const Color(0xFFFFB300),
      ),
      if (m.homeScore > 0 || m.awayScore > 0)
        _MatchEvent(
          text: AppStrings.goalEvent(
            m.homeScore >= m.awayScore ? m.home : m.away,
            m.homeScore,
            m.awayScore,
          ),
          icon: Icons.sports_soccer,
          color: Colors.black87,
        ),
      _MatchEvent(
        text: AppStrings.halfTime(m.homeScore, m.awayScore),
        icon: Icons.timer,
        color: Colors.blueGrey,
      ),
    ];
  }
}

// ── models / small widgets ────────────────────────────────────

class _MatchEvent {
  _MatchEvent({required this.text, required this.icon, required this.color});
  final String text;
  final IconData icon;
  final Color color;
}

class _TeamBlock extends StatelessWidget {
  _TeamBlock({required this.name, required this.color})
    : _useDarkText = color.computeLuminance() > 0.85;

  final String name;
  final Color color;
  final bool _useDarkText;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            name.characters.first,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _useDarkText ? AppColors.textPrimary : color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HalfScoreCard extends StatelessWidget {
  const _HalfScoreCard({required this.label, required this.score});

  final String label;
  final String score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '-  ',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (score != '-')
            Text(
              '  $score',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          Text(
            '  -',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.icon, this.label, this.color);

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final _MatchEvent event;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                event.text,
                style: const TextStyle(fontSize: 13, height: 1.35),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Icon(event.icon, size: 14, color: event.color),
              ),
              Container(width: 1.5, height: 20, color: const Color(0xFFE0E0E0)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StandingsCard extends StatelessWidget {
  const _StandingsCard({required this.home, required this.away});

  final String home;
  final String away;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (1, home, 12, 8, 2, 2, 26),
      (2, away, 12, 7, 3, 2, 24),
      (3, AppStrings.demoTeamA, 12, 6, 3, 3, 21),
      (4, AppStrings.demoTeamB, 12, 5, 4, 3, 19),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    AppStrings.rankHeader,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Text(
                    AppStrings.teamHeader,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    AppStrings.matchesHeader,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    AppStrings.winsHeader,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    AppStrings.drawsHeader,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    AppStrings.lossesHeader,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    AppStrings.pointsHeader,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${r.$1}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      r.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: (r.$2 == home || r.$2 == away)
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: (r.$2 == home || r.$2 == away)
                            ? AppColors.hotPink
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('${r.$3}', textAlign: TextAlign.center),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('${r.$4}', textAlign: TextAlign.center),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('${r.$5}', textAlign: TextAlign.center),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('${r.$6}', textAlign: TextAlign.center),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${r.$7}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.match});

  final ScheduleMatch match;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${match.home} vs ${match.away}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppStrings.leagueLabel}${match.league}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            '${AppStrings.kickoffLabel}${match.time}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Text(
            AppStrings.previewAnalysis,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.previewText(
              match.home,
              match.away,
              match.homeScore,
              match.awayScore,
            ),
            style: const TextStyle(
              height: 1.5,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineupLegend extends StatelessWidget {
  const _LineupLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _PlayerDot extends StatelessWidget {
  const _PlayerDot({
    required this.top,
    required this.left,
    required this.name,
    required this.home,
  });

  final double top;
  final double left;
  final String name;
  final bool home;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(left * 2 - 1, top * 2 - 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: home ? AppColors.hotPink : const Color(0xFF1565C0),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 4,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              name.characters.first,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Goal shape
    final goal = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.35),
        width: size.width * 0.55,
        height: size.height * 0.45,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(goal, paint);
    // Net lines
    final net = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (var i = 0; i < 6; i++) {
      final x = size.width * 0.25 + i * size.width * 0.1;
      canvas.drawLine(
        Offset(x, size.height * 0.15),
        Offset(x, size.height * 0.55),
        net,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final margin = size.width * 0.06;
    final field = Rect.fromLTRB(
      margin,
      margin,
      size.width - margin,
      size.height - margin,
    );
    canvas.drawRect(field, paint);

    // Center line
    canvas.drawLine(
      Offset(field.left, field.center.dy),
      Offset(field.right, field.center.dy),
      paint,
    );
    // Center circle
    canvas.drawCircle(field.center, size.width * 0.12, paint);
    canvas.drawCircle(field.center, 3, paint..style = PaintingStyle.fill);
    paint.style = PaintingStyle.stroke;

    // Penalty boxes
    final boxH = size.height * 0.14;
    final boxW = size.width * 0.55;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(field.center.dx, field.top + boxH / 2),
        width: boxW,
        height: boxH,
      ),
      paint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(field.center.dx, field.bottom - boxH / 2),
        width: boxW,
        height: boxH,
      ),
      paint,
    );

    // Goals
    final goalW = size.width * 0.22;
    final goalH = size.height * 0.035;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(field.center.dx, field.top),
        width: goalW,
        height: goalH,
      ),
      paint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(field.center.dx, field.bottom),
        width: goalW,
        height: goalH,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
