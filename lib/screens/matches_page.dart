import 'package:flutter/material.dart';
import '../core/app_enums.dart';
import '../core/app_strings.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/profile_scaffold.dart';
import 'match_detail_page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  LeagueFilter _league = LeagueFilter.all;

  static const _leagues = LeagueFilter.values;

  List<ScheduleItem> get _items {
    if (_league == LeagueFilter.all) return MockData.schedules;
    return MockData.schedules
        .where((s) => s.league.contains(_league.label) || _matchLeague(s))
        .toList();
  }

  bool _matchLeague(ScheduleItem item) {
    switch (_league) {
      case LeagueFilter.worldCup:
        return item.isWorldCup;
      case LeagueFilter.nba:
        return item.isBasketball;
      case LeagueFilter.esports:
        return item.isEsports;
      case LeagueFilter.ufc:
      case LeagueFilter.all:
        return false;
    }
  }

  ScheduleMatch _toScheduleMatch(ScheduleItem m, int index) {
    // Prefer existing schedule match data when names align
    final found = MockData.scheduleMatches.where(
      (s) =>
          s.home.contains(m.home) ||
          s.away.contains(m.away) ||
          m.home.contains(s.home) ||
          m.away.contains(s.away),
    );
    if (found.isNotEmpty) return found.first;

    final sport = m.isBasketball
        ? SportType.basketball
        : m.isEsports
            ? SportType.esports
            : SportType.football;

    return ScheduleMatch(
      id: 'events_$index',
      dayId: 'today',
      sport: sport,
      time: m.time.contains(' ') ? m.time.split(' ').last : m.time,
      league: m.league,
      home: m.home,
      away: m.away,
      homeScore: m.isLive ? 1 : 0,
      awayScore: m.isLive ? 0 : 0,
      status: m.isLive
          ? ScheduleMatchStatus.live
          : ScheduleMatchStatus.upcoming,
      homeColor: m.isBasketball
          ? const Color(0xFF552583)
          : m.isEsports
              ? const Color(0xFFE0AA3E)
              : const Color(0xFF1B5E20),
      awayColor: m.isBasketball
          ? const Color(0xFF1D428A)
          : m.isEsports
              ? const Color(0xFFB71C1C)
              : const Color(0xFF0D47A1),
    );
  }

  void _openDetail(ScheduleItem m, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(match: _toScheduleMatch(m, index)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      body: Column(
        children: [
          GradientHeader(
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Text(
                  AppStrings.eventsTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final l in _leagues)
                        GestureDetector(
                          onTap: () => setState(() => _league = l),
                          child: _LeagueChip(
                            label: l.label,
                            selected: _league == l,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.sports_outlined,
                    message: AppStrings.noEvents,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = items[index];
                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openDetail(m, index),
                          child: Ink(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: AppColors.borderLight),
                              boxShadow: AppShadows.card,
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      m.league,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (m.isLive)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.hotPink
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              size: 6,
                                              color: AppColors.hotPink,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              AppStrings.liveNowShort,
                                              style: TextStyle(
                                                color: AppColors.hotPink,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      Text(
                                        m.time,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.chevron_right,
                                      size: 18,
                                      color: AppColors.tabInactive,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.home,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.bgGrey,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        m.isLive ? 'VS' : m.time,
                                        style: TextStyle(
                                          fontSize: m.isLive ? 14 : 11,
                                          fontWeight: FontWeight.w700,
                                          color: m.isLive
                                              ? AppColors.primaryPurple
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        m.away,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  AppStrings.tapForMatchDetails,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.hotPink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LeagueChip extends StatelessWidget {
  const _LeagueChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? AppColors.primaryPurple : Colors.white,
        ),
      ),
    );
  }
}
