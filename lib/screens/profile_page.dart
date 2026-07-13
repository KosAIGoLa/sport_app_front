import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../data/user_store.dart';
import '../theme/app_theme.dart';
import 'profile/bets_page.dart';
import 'profile/daily_tasks_page.dart';
import 'profile/edit_profile_page.dart';
import 'profile/favorites_page.dart';
import 'profile/gifts_page.dart';
import 'profile/help_page.dart';
import 'profile/history_page.dart';
import 'profile/relations_page.dart';
import 'profile/settings_page.dart';
import 'profile/wallet_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final profile = userStore.profile;
        return Scaffold(
          backgroundColor: AppColors.bgGrey,
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, top + 20, 12, 28),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _open(context, const EditProfilePage()),
                          child: Stack(
                            children: [
                              Container(
                                width: 74,
                                height: 74,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2.5),
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.softPink,
                                      AppColors.primaryPurple,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.fabGradient,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.edit_rounded,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _open(context, const EditProfilePage()),
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.nickname,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'ID: ${profile.userId}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (profile.bio.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    profile.bio,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _open(context, const SettingsPage()),
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                          ),
                          tooltip: AppStrings.settings,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Stat(
                          label: AppStrings.following,
                          value: '${userStore.followingCount}',
                          onTap: () => _open(
                            context,
                            const RelationsPage(type: RelationType.following),
                          ),
                        ),
                        _Stat(
                          label: AppStrings.followers,
                          value: '${userStore.followersCount}',
                          onTap: () => _open(
                            context,
                            const RelationsPage(type: RelationType.followers),
                          ),
                        ),
                        _Stat(
                          label: AppStrings.likes,
                          value: userStore.likesLabel,
                          onTap: () => _open(context, const LikesPage()),
                        ),
                        _Stat(
                          label: AppStrings.points,
                          value: '${userStore.points}',
                          onTap: () => _open(context, const PointsPage()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  children: [
                    _MenuCard(
                      items: [
                        _MenuItem(
                          Icons.history,
                          AppStrings.watchHistory,
                          badge: userStore.history.isEmpty
                              ? null
                              : '${userStore.history.length}',
                          onTap: () => _open(context, const HistoryPage()),
                        ),
                        _MenuItem(
                          Icons.favorite_border,
                          AppStrings.myFavorites,
                          badge: userStore.favorites.isEmpty
                              ? null
                              : '${userStore.favorites.length}',
                          onTap: () => _open(context, const FavoritesPage()),
                        ),
                        _MenuItem(
                          Icons.card_giftcard,
                          AppStrings.myGifts,
                          onTap: () => _open(context, const GiftsPage()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _MenuCard(
                      items: [
                        _MenuItem(
                          Icons.assignment_outlined,
                          AppStrings.dailyTasks,
                          badge: _taskBadge(),
                          onTap: () => _open(context, const DailyTasksPage()),
                        ),
                        _MenuItem(
                          Icons.emoji_events_outlined,
                          AppStrings.myBets,
                          onTap: () => _open(context, const BetsPage()),
                        ),
                        _MenuItem(
                          Icons.wallet_outlined,
                          AppStrings.wallet,
                          subtitle:
                              '¥${userStore.balance.toStringAsFixed(2)}',
                          onTap: () => _open(context, const WalletPage()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _MenuCard(
                      items: [
                        _MenuItem(
                          Icons.help_outline,
                          AppStrings.helpFeedback,
                          onTap: () => _open(context, const HelpPage()),
                        ),
                        _MenuItem(
                          Icons.info_outline,
                          AppStrings.aboutUs,
                          onTap: () => _open(context, const AboutPage()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _taskBadge() {
    final claimable =
        userStore.tasks.where((t) => t.completed && !t.claimed).length;
    if (claimable <= 0) return null;
    return '$claimable';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(
    this.icon,
    this.title, {
    required this.onTap,
    this.subtitle,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final VoidCallback onTap;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              ListTile(
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryPurple.withValues(alpha: 0.12),
                        AppColors.primaryMagenta.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(items[i].icon, color: AppColors.primaryPurple, size: 20),
                ),
                title: Text(
                  items[i].title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.15,
                  ),
                ),
                subtitle: items[i].subtitle == null
                    ? null
                    : Text(
                        items[i].subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (items[i].badge != null)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.fabGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          items[i].badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textTertiary),
                  ],
                ),
                onTap: items[i].onTap,
              ),
              if (i < items.length - 1)
                const Divider(height: 1, indent: 64, color: AppColors.borderLight),
            ],
          ],
        ),
      ),
    );
  }
}
