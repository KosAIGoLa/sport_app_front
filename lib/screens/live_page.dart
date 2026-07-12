import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../data/user_store.dart';
import '../models/live_stream.dart';
import '../theme/app_theme.dart';
import '../widgets/category_tabs.dart';
import '../widgets/daily_task_fab.dart';
import '../widgets/gradient_header.dart';
import '../widgets/home_banner.dart';
import '../widgets/home_quick_nav.dart';
import '../widgets/live_stream_card.dart';
import '../widgets/profile_scaffold.dart';
import '../widgets/schedule_view.dart';
import '../widgets/upcoming_match_card.dart';
import 'live_detail_page.dart';
import 'match_detail_page.dart';
import 'profile/daily_tasks_page.dart';
import 'today_matches_page.dart';

class LivePage extends StatefulWidget {
  const LivePage({super.key});

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  StreamCategory _category = StreamCategory.recommend;
  String _chip = '全部';
  String _query = '';
  HomeQuickFilter _quickFilter = HomeQuickFilter.hot;

  bool get _isRecommend => _category == StreamCategory.recommend;
  bool get _isSchedule => _category == StreamCategory.schedule;

  List<String> get _chips {
    final base = MockData.byCategory(_category);
    final labels = <String>{'全部'};
    for (final s in base) {
      if (s.chipLabel.isNotEmpty) labels.add(s.chipLabel);
    }
    final ordered = <String>['全部'];
    for (final c in MockData.filterChips) {
      if (labels.contains(c) && c != '全部') ordered.add(c);
    }
    for (final c in labels) {
      if (!ordered.contains(c)) ordered.add(c);
    }
    return ordered;
  }

  List<LiveStream> get _filtered {
    var list = MockData.byCategory(_category);

    if (_isRecommend) {
      if (_quickFilter == HomeQuickFilter.worldCup) {
        list = list
            .where(
              (s) =>
                  (s.tag != null && s.tag!.contains('世界杯')) ||
                  s.subtitle.contains('世界杯') ||
                  s.chipLabel.contains('世界杯') ||
                  s.category == StreamCategory.football,
            )
            .toList();
      } else {
        // 热门推荐：按人气排序
        list = List.of(list)
          ..sort((a, b) => b.viewers.compareTo(a.viewers));
      }
    } else if (_chip != '全部') {
      list = list
          .where(
            (s) =>
                s.chipLabel == _chip ||
                s.subtitle.contains(_chip) ||
                (s.tag != null && _chip.contains(s.tag!)),
          )
          .toList();
      if (list.isEmpty) {
        list = MockData.byCategory(_category);
      }
    }

    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list
          .where(
            (s) =>
                s.title.toLowerCase().contains(q) ||
                s.hostName.toLowerCase().contains(q) ||
                s.subtitle.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  List<UpcomingMatch> get _upcomingForFilter {
    final all = MockData.upcomingMatches;
    if (_quickFilter == HomeQuickFilter.worldCup) {
      return all.where((m) => m.league == '世界杯').toList();
    }
    return all;
  }

  bool _isWorldCupStream(LiveStream stream) {
    return (stream.tag != null && stream.tag!.contains('世界杯')) ||
        stream.subtitle.contains('世界杯') ||
        stream.chipLabel.contains('世界杯');
  }

  ScheduleMatch _upcomingToSchedule(UpcomingMatch m) {
    final found = MockData.scheduleMatches.where(
      (s) =>
          s.home.contains(m.home) ||
          s.away.contains(m.away) ||
          m.home.contains(s.home) ||
          m.away.contains(s.away),
    );
    if (found.isNotEmpty) return found.first;

    return ScheduleMatch(
      id: m.id,
      dayId: 'today',
      sport: m.league.contains('NBA')
          ? '篮球'
          : m.league.contains('电竞')
              ? '电竞'
              : '足球',
      time: m.time,
      league: m.league,
      home: m.home,
      away: m.away,
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.upcoming,
      homeColor: const Color(0xFF002395),
      awayColor: const Color(0xFFC60B1E),
    );
  }

  ScheduleMatch _streamToSchedule(LiveStream stream) {
    final found = MockData.scheduleMatches.where(
      (s) =>
          s.home.contains(stream.homeTeam) ||
          s.away.contains(stream.awayTeam) ||
          stream.homeTeam.contains(s.home) ||
          stream.title.contains(s.home),
    );
    if (found.isNotEmpty) return found.first;

    return ScheduleMatch(
      id: 'stream_${stream.id}',
      dayId: 'today',
      sport: stream.category == StreamCategory.basketball
          ? '篮球'
          : stream.category == StreamCategory.esports
              ? '电竞'
              : '足球',
      time: '进行中',
      league: stream.subtitle,
      home: stream.homeTeam,
      away: stream.awayTeam,
      homeScore: 0,
      awayScore: 0,
      status: stream.isLive
          ? ScheduleMatchStatus.live
          : ScheduleMatchStatus.upcoming,
      homeColor: stream.thumbnailColors.isNotEmpty
          ? stream.thumbnailColors[0]
          : const Color(0xFF1B5E20),
      awayColor: stream.thumbnailColors.length > 1
          ? stream.thumbnailColors[1]
          : const Color(0xFF0D47A1),
    );
  }

  void _openMatchDetail(ScheduleMatch match) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MatchDetailPage(match: match)),
    );
  }

  void _openStream(LiveStream stream) {
    // 首页「正在直播」等直播卡片 → 主播 + 聊天室直播间
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LiveDetailPage(stream: stream)),
    );
  }

  void _openTodayMatches() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TodayMatchesPage()),
    );
  }

  /// 首页「世界杯」入口：进入世界杯筛选并打开首场赛事详情
  void _onWorldCupEntry() {
    setState(() => _quickFilter = HomeQuickFilter.worldCup);
    final cups = MockData.upcomingMatches
        .where((m) => m.league == '世界杯')
        .toList();
    if (cups.isNotEmpty) {
      _openMatchDetail(_upcomingToSchedule(cups.first));
      return;
    }
    final streamCup = MockData.streams.where(_isWorldCupStream);
    if (streamCup.isNotEmpty) {
      _openMatchDetail(_streamToSchedule(streamCup.first));
    }
  }

  void _onBannerTap(HomeBanner banner) {
    if (banner.badge.contains('世界杯')) {
      setState(() {
        _category = StreamCategory.recommend;
        _quickFilter = HomeQuickFilter.worldCup;
      });
      _onWorldCupEntry();
      return;
    }
    if (banner.badge.contains('电竞')) {
      setState(() => _category = StreamCategory.esports);
      showAppSnack(context, '已进入电竞专区');
      return;
    }
    if (banner.badge.contains('福利')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DailyTasksPage()),
      );
      return;
    }
    // 默认：展示公告详情
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        banner.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        banner.badge,
                        style: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(banner.body, style: const TextStyle(height: 1.45)),
                const SizedBox(height: 10),
                Text(
                  banner.domains,
                  style: const TextStyle(
                    color: AppColors.fireOrange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  banner.footer,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  child: const Text('我知道了'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onMatchTap(UpcomingMatch match) {
    // 预约赛程卡（含世界杯）→ 赛事详情 img10
    _openMatchDetail(_upcomingToSchedule(match));
  }

  void _onQuickFilterSelected(HomeQuickFilter f) {
    if (f == HomeQuickFilter.worldCup) {
      _onWorldCupEntry();
      return;
    }
    setState(() => _quickFilter = f);
  }

  Future<void> _shareHome() async {
    final result = await showModalBottomSheet<String>(
      context: context,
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
                  '分享体育直播',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('复制链接'),
                onTap: () => Navigator.pop(ctx, '复制链接'),
              ),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: const Text('分享给好友'),
                onTap: () => Navigator.pop(ctx, '好友'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted || result == null) return;
    userStore.onLiveShared();
    showAppSnack(
      context,
      result == '复制链接' ? '首页链接已复制' : '已分享给$result（演示）',
    );
  }


  void _onCategorySelected(StreamCategory c) {
    setState(() {
      _category = c;
      _chip = '全部';
      if (c == StreamCategory.recommend) {
        _quickFilter = HomeQuickFilter.hot;
      }
    });
  }

  Widget _buildHeader() {
    if (_isSchedule) {
      final top = MediaQuery.paddingOf(context).top;
      return Container(
        color: Colors.white,
        padding: EdgeInsets.only(top: top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            SearchBarField(
              light: true,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 10),
            CategoryTabs(
              selected: _category,
              light: true,
              onSelected: _onCategorySelected,
            ),
            const SizedBox(height: 4),
          ],
        ),
      );
    }

    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          SearchBarField(
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          CategoryTabs(
            selected: _category,
            onSelected: _onCategorySelected,
          ),
          if (_isRecommend) ...[
            const SizedBox(height: 8),
            HomeBannerCarousel(
              banners: MockData.homeBanners,
              onTap: _onBannerTap,
            ),
            const SizedBox(height: 12),
          ] else ...[
            const SizedBox(height: 4),
            FilterChipsRow(
              chips: _chips,
              selected: _chip,
              onSelected: (c) => setState(() => _chip = c),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isSchedule) {
      return ScheduleView(query: _query);
    }

    final streams = _filtered;

    if (streams.isEmpty && !_isRecommend) {
      return const Center(
        child: Text(
          '没有更多数据',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (_isRecommend) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 4)),
          SliverToBoxAdapter(
            child: HomeQuickNav(
              selected: _quickFilter,
              onSelected: _onQuickFilterSelected,
              onTodayMatches: _openTodayMatches,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(
            child: UpcomingMatchList(
              matches: _upcomingForFilter,
              onOpenMatch: _onMatchTap,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Text(
                    '正在直播',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.sensors_rounded,
                      size: 16, color: AppColors.hotPink),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
        ],
        if (streams.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                '没有更多数据',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 100),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.78,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final stream = streams[index];
                  return LiveStreamCard(
                    stream: stream,
                    onTap: () => _openStream(stream),
                  );
                },
                childCount: streams.length,
              ),
            ),
          ),
        if (streams.isNotEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Center(
                child: Text(
                  '没有更多数据',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildBody()),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: DailyTaskFab(
              onDailyTask: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DailyTasksPage()),
                );
              },
              onShare: _shareHome,
            ),
          ),
        ],
      ),
    );
  }
}
