import 'package:flutter/material.dart';
import '../core/app_enums.dart';
import '../core/app_strings.dart';
import '../data/mock_data.dart';
import '../data/user_store.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_scaffold.dart';
import 'match_detail_page.dart';

class TodayMatchesPage extends StatelessWidget {
  const TodayMatchesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final matches = MockData.upcomingMatches;
    final live = MockData.schedules.where((s) => s.isLive).toList();

    return ProfileScaffold(
      title: AppStrings.todayMatches,
      body: ListenableBuilder(
        listenable: userStore,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              if (live.isNotEmpty) ...[
                const Text(
                  AppStrings.inProgressTitle,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                for (final m in live)
                  _LiveMatchTile(item: m),
                const SizedBox(height: 16),
              ],
              const Text(
                AppStrings.upcomingAndBooking,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final m in matches) _UpcomingTile(match: m),
            ],
          );
        },
      ),
    );
  }
}

class _LiveMatchTile extends StatelessWidget {
  const _LiveMatchTile({required this.item});

  final ScheduleItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          final found = MockData.scheduleMatches.where(
            (s) =>
                s.home.contains(item.home) ||
                s.away.contains(item.away) ||
                item.home.contains(s.home),
          );
          final match = found.isNotEmpty
              ? found.first
              : ScheduleMatch(
                  id: 'today_${item.home}',
                  dayId: 'today',
                  sport: item.isBasketball
                      ? SportType.basketball
                      : item.isEsports
                          ? SportType.esports
                          : SportType.football,
                  time: item.time.contains(' ')
                      ? item.time.split(' ').last
                      : item.time,
                  league: item.league,
                  home: item.home,
                  away: item.away,
                  homeScore: 1,
                  awayScore: 0,
                  status: ScheduleMatchStatus.live,
                  homeColor: const Color(0xFF1B5E20),
                  awayColor: const Color(0xFF0D47A1),
                );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MatchDetailPage(match: match),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${item.home} vs ${item.away}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.hotPink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  AppStrings.liveNowShort,
                  style: TextStyle(
                    color: AppColors.hotPink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.tabInactive),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.match});

  final UpcomingMatch match;

  ScheduleMatch get _detail {
    return ScheduleMatch(
      id: match.id,
      dayId: 'today',
      sport: match.isNba
          ? SportType.basketball
          : match.isEsports
              ? SportType.esports
              : SportType.football,
      time: match.time,
      league: match.league,
      home: match.home,
      away: match.away,
      homeScore: 0,
      awayScore: 0,
      status: ScheduleMatchStatus.upcoming,
      homeColor: const Color(0xFF1B5E20),
      awayColor: const Color(0xFF0D47A1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reserved = userStore.isMatchReserved(match.id);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MatchDetailPage(match: _detail),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.league,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${match.homeFlag} ${match.home}  vs  ${match.awayFlag} ${match.away}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${match.date} ${match.time}',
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
                  final now = userStore.toggleMatchReserve(match.id);
                  showAppSnack(
                    context,
                    now ? AppStrings.reserveSuccess : AppStrings.cancelReservation,
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor:
                      reserved ? AppColors.primaryPurple : AppColors.hotPink,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(reserved ? AppStrings.reservedFull : AppStrings.reserve),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
