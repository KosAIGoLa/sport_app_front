import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum HomeQuickFilter { worldCup, hot }

class HomeQuickNav extends StatelessWidget {
  const HomeQuickNav({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onTodayMatches,
  });

  final HomeQuickFilter selected;
  final ValueChanged<HomeQuickFilter> onSelected;
  final VoidCallback onTodayMatches;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.emoji_events_rounded,
            label: '世界杯',
            color: const Color(0xFFE11D48),
            selected: selected == HomeQuickFilter.worldCup,
            onTap: () => onSelected(HomeQuickFilter.worldCup),
          ),
          const SizedBox(width: 10),
          _NavItem(
            icon: Icons.local_fire_department_rounded,
            label: '热门推荐',
            color: AppColors.hotPink,
            selected: selected == HomeQuickFilter.hot,
            onTap: () => onSelected(HomeQuickFilter.hot),
          ),
          const Spacer(),
          Material(
            color: AppColors.textPrimary,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: InkWell(
              onTap: onTodayMatches,
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_month_rounded,
                        color: Colors.white, size: 15),
                    SizedBox(width: 5),
                    Text(
                      '今日赛事',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.25) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color.withValues(alpha: selected ? 0.18 : 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: color, size: 17),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                letterSpacing: -0.2,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
