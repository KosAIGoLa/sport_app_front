import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../theme/app_theme.dart';

enum HomeQuickFilter { worldCup, hot }

/// 首页「世界杯 / 热门」筛选 + 今日赛事入口。
class HomeQuickNav extends StatelessWidget {
  const HomeQuickNav({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onTodayMatches,
    this.worldCupCount = 0,
    this.hotCount = 0,
  });

  final HomeQuickFilter selected;
  final ValueChanged<HomeQuickFilter> onSelected;
  final VoidCallback onTodayMatches;
  final int worldCupCount;
  final int hotCount;

  bool get _isCup => selected == HomeQuickFilter.worldCup;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ThemeBanner(
            isWorldCup: _isCup,
            count: _isCup ? worldCupCount : hotCount,
            onTodayMatches: onTodayMatches,
            onBannerTap: () {
              if (_isCup) {
                onSelected(HomeQuickFilter.worldCup);
              } else {
                onSelected(HomeQuickFilter.hot);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SegmentBar(
                  selected: selected,
                  onSelected: onSelected,
                  worldCupCount: worldCupCount,
                  hotCount: hotCount,
                ),
              ),
              const SizedBox(width: 10),
              _TodayChip(onTap: onTodayMatches),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeBanner extends StatelessWidget {
  const _ThemeBanner({
    required this.isWorldCup,
    required this.count,
    required this.onTodayMatches,
    required this.onBannerTap,
  });

  final bool isWorldCup;
  final int count;
  final VoidCallback onTodayMatches;
  final VoidCallback onBannerTap;

  @override
  Widget build(BuildContext context) {
    final colors = isWorldCup
        ? const [Color(0xFF0B3D2E), Color(0xFF1B7A4E), Color(0xFFC9A227)]
        : const [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onBannerTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          height: 88,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
              stops: const [0.0, 0.55, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: colors[1].withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: -4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Stack(
              children: [
                // Pitch / mesh decoration
                Positioned(
                  right: -20,
                  top: -24,
                  child: _DecoCircle(
                    size: 100,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                Positioned(
                  right: 48,
                  bottom: -36,
                  child: _DecoCircle(
                    size: 80,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                if (isWorldCup)
                  Positioned(
                    right: 12,
                    top: 10,
                    bottom: 10,
                    child: Opacity(
                      opacity: 0.18,
                      child: Icon(
                        Icons.sports_soccer_rounded,
                        size: 72,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  )
                else
                  Positioned(
                    right: 12,
                    top: 10,
                    bottom: 10,
                    child: Opacity(
                      opacity: 0.16,
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        size: 72,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Icon(
                          isWorldCup
                              ? Icons.emoji_events_rounded
                              : Icons.whatshot_rounded,
                          color: isWorldCup
                              ? const Color(0xFFF5D76E)
                              : const Color(0xFFFFC0CB),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isWorldCup
                                  ? AppStrings.worldCup2026
                                  : AppStrings.hotReservation,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isWorldCup
                                  ? (count > 0
                                      ? AppStrings.worldCupBookingCount(count)
                                      : AppStrings.worldCupBookingHint)
                                  : (count > 0
                                      ? AppStrings.hotBookingCount(count)
                                      : AppStrings.hotBookingHint),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: onTodayMatches,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_month_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    AppStrings.today,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentBar extends StatelessWidget {
  const _SegmentBar({
    required this.selected,
    required this.onSelected,
    required this.worldCupCount,
    required this.hotCount,
  });

  final HomeQuickFilter selected;
  final ValueChanged<HomeQuickFilter> onSelected;
  final int worldCupCount;
  final int hotCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentItem(
              label: AppStrings.worldCup,
              icon: Icons.emoji_events_rounded,
              selected: selected == HomeQuickFilter.worldCup,
              accent: const Color(0xFF059669),
              count: worldCupCount,
              onTap: () => onSelected(HomeQuickFilter.worldCup),
            ),
          ),
          Expanded(
            child: _SegmentItem(
              label: AppStrings.hotRecommend,
              icon: Icons.local_fire_department_rounded,
              selected: selected == HomeQuickFilter.hot,
              accent: const Color(0xFFF97316),
              count: hotCount,
              onTap: () => onSelected(HomeQuickFilter.hot),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
    this.count = 0,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? accent : AppColors.textTertiary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? accent.withValues(alpha: 0.12)
                      : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: selected ? accent : AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TodayChip extends StatelessWidget {
  const _TodayChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.textPrimary,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today_rounded, color: Colors.white, size: 14),
              SizedBox(width: 5),
              Text(
                AppStrings.todayMatches,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecoCircle extends StatelessWidget {
  const _DecoCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
