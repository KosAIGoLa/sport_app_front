import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../theme/app_theme.dart';
import 'community_page.dart';
import 'live_page.dart';
import 'matches_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = [
    LivePage(),
    MatchesPage(),
    NotificationsPage(),
    CommunityPage(),
    ProfilePage(),
  ];

  static const _items = [
    (Icons.videocam_rounded, Icons.videocam_outlined, AppStrings.navLive),
    (Icons.emoji_events_rounded, Icons.emoji_events_outlined, AppStrings.navMatches),
    (Icons.notifications_rounded, Icons.notifications_none_rounded, AppStrings.navNotifications),
    (Icons.grid_view_rounded, Icons.grid_view_outlined, AppStrings.navCommunity),
    (Icons.person_rounded, Icons.person_outline_rounded, AppStrings.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          border: const Border(
            top: BorderSide(color: AppColors.borderLight, width: 1),
          ),
          boxShadow: AppShadows.nav,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _NavItem(
                    icon: _items[i].$1,
                    outlined: _items[i].$2,
                    label: _items[i].$3,
                    selected: _index == i,
                    onTap: () => setState(() => _index = i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.outlined,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData outlined;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryPurple.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  selected ? icon : outlined,
                  color: selected ? AppColors.primaryPurple : AppColors.navInactive,
                  size: 24,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: -0.1,
                  color: selected ? AppColors.primaryPurple : AppColors.navInactive,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
