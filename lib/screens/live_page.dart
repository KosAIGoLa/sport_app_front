import 'package:flutter/material.dart';
import '../core/app_strings.dart';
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
import '../widgets/animated_pulse_icon.dart';
import '../widgets/section_header.dart';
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
  String _chip = AppStrings.all;
  String _query = '';
  HomeQuickFilter _quickFilter = HomeQuickFilter.hot;

  bool get _isRecommend => _category == StreamCategory.recommend;
  bool get _isSchedule => _category == StreamCategory.schedule;
  bool get _isHost => _category == StreamCategory.host;
  bool get _isBlockchain => _category == StreamCategory.blockchain;

  List<String> get _chips {
    final base = MockData.byCategory(_category);
    final labels = <String>{AppStrings.all};
    for (final s in base) {
      if (s.chipLabel.isNotEmpty) labels.add(s.chipLabel);
    }
    final ordered = <String>[AppStrings.all];
    for (final c in MockData.filterChips) {
      if (labels.contains(c) && c != AppStrings.all) ordered.add(c);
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
            .where((s) => s.isWorldCup || s.category == StreamCategory.football)
            .toList();
      } else {
        // 热门推荐：按人气排序
        list = List.of(list)..sort((a, b) => b.viewers.compareTo(a.viewers));
      }
    } else if (_chip != AppStrings.all) {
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
      return all.where((m) => m.isWorldCup).toList();
    }
    return all;
  }

  bool _isWorldCupStream(LiveStream stream) => stream.isWorldCup;

  ScheduleMatch _upcomingToSchedule(UpcomingMatch m) {
    final found = MockData.scheduleMatches.where(
      (s) =>
          s.home.contains(m.home) ||
          s.away.contains(m.away) ||
          m.home.contains(s.home) ||
          m.away.contains(s.away),
    );
    if (found.isNotEmpty) return found.first;

    final sport = m.isNba
        ? SportType.basketball
        : m.isEsports
        ? SportType.esports
        : SportType.football;

    return ScheduleMatch(
      id: m.id,
      dayId: 'today',
      sport: sport,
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
      sport: SportTypeX.fromStreamCategory(stream.category),
      time: AppStrings.statusInProgress,
      league: stream.subtitle,
      home: stream.homeTeam,
      away: stream.awayTeam,
      homeScore: 0,
      awayScore: 0,
      status: stream.isLive
          ? ScheduleMatchStatus.live
          : ScheduleMatchStatus.upcoming,
      homeColor: stream.color0,
      awayColor: stream.color1,
    );
  }

  void _openMatchDetail(ScheduleMatch match) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => MatchDetailPage(match: match)));
  }

  void _openStream(LiveStream stream) {
    // 首页「正在直播」等直播卡片 → 主播 + 聊天室直播间
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => LiveDetailPage(stream: stream)));
  }

  void _openTodayMatches() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TodayMatchesPage()));
  }

  /// 首页「世界杯」入口：进入世界杯筛选并打开首场赛事详情
  void _onWorldCupEntry() {
    setState(() => _quickFilter = HomeQuickFilter.worldCup);
    final cups = MockData.upcomingMatches.where((m) => m.isWorldCup).toList();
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
    switch (banner.badgeType) {
      case BadgeType.worldCup:
        setState(() {
          _category = StreamCategory.recommend;
          _quickFilter = HomeQuickFilter.worldCup;
        });
        _onWorldCupEntry();
        return;
      case BadgeType.esports:
        setState(() => _category = StreamCategory.esports);
        showAppSnack(context, AppStrings.enteredEsportsZone);
        return;
      case BadgeType.welfare:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const DailyTasksPage()));
        return;
      case BadgeType.live:
      case BadgeType.generic:
        break;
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
                  child: const Text(AppStrings.gotIt),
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
    setState(() => _quickFilter = f);
  }

  int get _worldCupUpcomingCount =>
      MockData.upcomingMatches.where((m) => m.isWorldCup).length;

  int get _hotUpcomingCount => MockData.upcomingMatches.length;

  List<LiveStream> get _hotHosts {
    var list = List.of(MockData.streams);
    if (!_isRecommend && !_isHost && !_isBlockchain) {
      list = list.where((s) => s.category == _category).toList();
    }
    list.sort((a, b) => b.viewers.compareTo(a.viewers));
    return list.take(10).toList();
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
                  AppStrings.shareHomeTitle,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text(AppStrings.copyLink),
                onTap: () => Navigator.pop(ctx, AppStrings.copyLink),
              ),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: const Text(AppStrings.shareToFriend),
                onTap: () => Navigator.pop(ctx, AppStrings.friend),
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
      result == AppStrings.copyLink
          ? AppStrings.homeLinkCopied
          : AppStrings.sharedTo(result),
    );
  }

  void _onCategorySelected(StreamCategory c) {
    setState(() {
      _category = c;
      _chip = AppStrings.all;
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
          SearchBarField(onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 10),
          CategoryTabs(selected: _category, onSelected: _onCategorySelected),
          if (_isRecommend) ...[
            const SizedBox(height: 10),
            HomeBannerCarousel(
              banners: MockData.homeBanners,
              onTap: _onBannerTap,
            ),
            const SizedBox(height: 14),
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

  Widget _buildHotHosts() {
    final hosts = _hotHosts;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDeep.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: -4,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFFF6B35),
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  AppStrings.hotHosts,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hosts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final host = hosts[index];
                  return GestureDetector(
                    onTap: () => _openStream(host),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: host.color0,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: host.color0.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              host.hostName.isNotEmpty
                                  ? host.hostName.characters.first
                                  : '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 58,
                          child: Text(
                            host.hostName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isSchedule) {
      return ScheduleView(query: _query);
    }

    final streams = _filtered;

    if (streams.isEmpty && !_isRecommend) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        message: AppStrings.noMoreData,
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (_isRecommend) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 6)),
          SliverToBoxAdapter(
            child: HomeQuickNav(
              selected: _quickFilter,
              onSelected: _onQuickFilterSelected,
              onTodayMatches: _openTodayMatches,
              worldCupCount: _worldCupUpcomingCount,
              hotCount: _hotUpcomingCount,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverToBoxAdapter(
            child: UpcomingMatchList(
              matches: _upcomingForFilter,
              onOpenMatch: _onMatchTap,
              emptyLabel: _quickFilter == HomeQuickFilter.worldCup
                  ? AppStrings.noWorldCupUpcoming
                  : AppStrings.noHotUpcoming,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
        if (!_isSchedule) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(child: _buildHotHosts()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SectionHeader(
              title: AppStrings.liveNow,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.hotPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AnimatedLiveIcon(size: 12, color: AppColors.hotPink),
                    const SizedBox(width: 3),
                    const Text(
                      AppStrings.liveBadge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.hotPink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        if (streams.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.inbox_outlined,
              message: AppStrings.noMoreData,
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
              delegate: SliverChildBuilderDelegate((context, index) {
                final stream = streams[index];
                return LiveStreamCard(
                  stream: stream,
                  onTap: () => _openStream(stream),
                );
              }, childCount: streams.length),
            ),
          ),
        if (streams.isNotEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: EmptyState(
                icon: Icons.inbox_outlined,
                message: AppStrings.noMoreData,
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
