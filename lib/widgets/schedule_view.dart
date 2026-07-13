import 'package:flutter/material.dart';
import '../core/app_enums.dart';
import '../core/app_strings.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../screens/match_detail_page.dart';
import 'profile_scaffold.dart';

/// 赛程 Tab 主体（对齐 img8 / img9）
class ScheduleView extends StatefulWidget {
  const ScheduleView({
    super.key,
    this.query = '',
  });

  final String query;

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  String _dayId = 'today';
  SportType _sport = SportType.football;

  List<ScheduleMatch> get _matches {
    var list = MockData.scheduleBy(dayId: _dayId, sport: _sport);
    final q = widget.query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (m) =>
                m.home.toLowerCase().contains(q) ||
                m.away.toLowerCase().contains(q) ||
                m.league.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  void _openMatch(ScheduleMatch m) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailPage(match: m),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;

    return Column(
      children: [
        // 日期条
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: ScheduleDateBar(
            days: MockData.scheduleDays,
            selectedId: _dayId,
            onSelected: (id) => setState(() => _dayId = id),
          ),
        ),
        const SizedBox(height: 12),
        // 球种筛选
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _SportChip(
                icon: Icons.sports_soccer,
                label: AppStrings.football,
                selected: _sport == SportType.football,
                onTap: () => setState(() => _sport = SportType.football),
              ),
              const SizedBox(width: 10),
              _SportChip(
                icon: Icons.sports_basketball,
                label: AppStrings.basketball,
                selected: _sport == SportType.basketball,
                onTap: () => setState(() => _sport = SportType.basketball),
              ),
              const SizedBox(width: 10),
              _SportChip(
                icon: Icons.sports_esports,
                label: AppStrings.esports,
                selected: _sport == SportType.esports,
                onTap: () => setState(() => _sport = SportType.esports),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: matches.isEmpty
              ? const EmptyState(
                  icon: Icons.calendar_month_outlined,
                  message: AppStrings.noMoreData,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                  physics: const BouncingScrollPhysics(),
                  itemCount: matches.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == matches.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: EmptyState(
                          icon: Icons.calendar_month_outlined,
                          message: AppStrings.noMoreData,
                        ),
                      );
                    }
                    return ScheduleMatchCard(
                      match: matches[index],
                      onTap: () => _openMatch(matches[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class ScheduleDateBar extends StatelessWidget {
  const ScheduleDateBar({
    super.key,
    required this.days,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ScheduleDay> days;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(day.id),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: selectedId == day.id
                        ? Colors.white.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: selectedId == day.id
                        ? Border.all(color: Colors.white24)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: day.isToday
                      ? Text(
                          day.label,
                          style: TextStyle(
                            color: selectedId == day.id
                                ? Colors.white
                                : Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              day.label,
                              style: TextStyle(
                                color: selectedId == day.id
                                    ? Colors.white
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: selectedId == day.id
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              day.subLabel,
                              style: TextStyle(
                                color: selectedId == day.id
                                    ? Colors.white70
                                    : Colors.white38,
                                fontSize: 10,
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
}

class _SportChip extends StatelessWidget {
  const _SportChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.primaryPurple, AppColors.primaryDeep],
                )
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.border,
          ),
          boxShadow: selected ? AppShadows.soft(AppColors.primaryPurple) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleMatchCard extends StatelessWidget {
  const ScheduleMatchCard({
    super.key,
    required this.match,
    this.onTap,
  });

  final ScheduleMatch match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppShadows.card,
          ),
          child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 30),
              child: Column(
                children: [
                  // Time + league
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.borderLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          match.time,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          match.league,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.tabInactive,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Teams + score
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _TeamBadge(
                              name: match.home,
                              color: match.homeColor,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              match.home,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          match.status == ScheduleMatchStatus.upcoming
                              ? 'VS'
                              : '${match.homeScore}  -  ${match.awayScore}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: match.status == ScheduleMatchStatus.upcoming
                                ? AppColors.textSecondary
                                : AppColors.hotPink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            _TeamBadge(
                              name: match.away,
                              color: match.awayColor,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              match.away,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Bottom status ribbon
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(
                child: CustomPaint(
                  painter: _RibbonPainter(
                    color: match.isWatchable
                        ? const Color(0xFF0F172A)
                        : AppColors.tabInactive,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(28, 6, 28, 8),
                    child: Text(
                      match.statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        name.characters.first,
        style: TextStyle(
          color: color.computeLuminance() > 0.7
              ? AppColors.textPrimary
              : color,
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
      ),
    );
  }
}

/// Trapezoid-like bottom ribbon for 直播中 / 进行中
class _RibbonPainter extends CustomPainter {
  _RibbonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(10, 0)
      ..lineTo(size.width - 10, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}
