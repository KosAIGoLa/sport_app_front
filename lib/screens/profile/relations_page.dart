import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

enum RelationType { following, followers }

class RelationsPage extends StatelessWidget {
  const RelationsPage({super.key, required this.type});

  final RelationType type;

  @override
  Widget build(BuildContext context) {
    final isFollowing = type == RelationType.following;
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final list = isFollowing ? userStore.following : userStore.followers;
        return ProfileScaffold(
          title: isFollowing ? '关注 (${list.length})' : '粉丝 (${list.length})',
          body: list.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline,
                  message: isFollowing ? '还没有关注任何人' : '还没有粉丝',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final user = list[index];
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        leading: CircleAvatar(
                          backgroundColor: user.avatarColor,
                          child: Text(
                            user.name.characters.first,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          user.subtitle,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        trailing: _FollowButton(
                          isFollowing: user.isFollowing,
                          onTap: () {
                            if (isFollowing) {
                              // Unfollow from following list
                              showConfirmDialog(
                                context,
                                title: '取消关注',
                                content: '确定取消关注 ${user.name} 吗？',
                                confirmText: '取消关注',
                              ).then((ok) {
                                if (ok) {
                                  userStore.unfollowById(user.id);
                                  if (context.mounted) {
                                    showAppSnack(context, '已取消关注 ${user.name}');
                                  }
                                }
                              });
                            } else {
                              userStore.toggleFollow(user);
                              showAppSnack(
                                context,
                                user.isFollowing ? '已关注 ${user.name}' : '已取消关注',
                              );
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.isFollowing, required this.onTap});

  final bool isFollowing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: isFollowing ? AppColors.textSecondary : AppColors.hotPink,
          side: BorderSide(
            color: isFollowing ? const Color(0xFFE0E0E0) : AppColors.hotPink,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          isFollowing ? '已关注' : '回关',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class LikesPage extends StatelessWidget {
  const LikesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        return ProfileScaffold(
          title: '获赞',
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      '累计获赞',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${userStore.likesReceived}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userStore.likesLabel,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    _LikeRow(name: '球迷001', action: '赞了你的动态', time: '2分钟前'),
                    const Divider(height: 1, indent: 56),
                    _LikeRow(name: '夜猫子', action: '赞了你的评论', time: '1小时前'),
                    const Divider(height: 1, indent: 56),
                    _LikeRow(name: '金球先生', action: '赞了你的预测', time: '昨天'),
                    const Divider(height: 1, indent: 56),
                    _LikeRow(name: '小透明', action: '赞了你的动态', time: '2天前'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LikeRow extends StatelessWidget {
  const _LikeRow({required this.name, required this.action, required this.time});

  final String name;
  final String action;
  final String time;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryPurple.withValues(alpha: 0.15),
        child: const Icon(Icons.favorite, color: AppColors.hotPink, size: 18),
      ),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(
              text: ' $action',
              style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      subtitle: Text(time, style: const TextStyle(fontSize: 12)),
    );
  }
}

class PointsPage extends StatelessWidget {
  const PointsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        return ProfileScaffold(
          title: '我的积分',
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('当前积分', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 6),
                    Text(
                      '${userStore.points}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilledButton(
                          onPressed: () {
                            final ok = userStore.points >= 100;
                            if (!ok) {
                              showAppSnack(context, '积分不足，满 100 可兑换 50 金币');
                              return;
                            }
                            userStore.exchangePoints(100, 50);
                            showAppSnack(context, '已用 100 积分兑换 50 金币');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryPurple,
                          ),
                          child: const Text('100积分 → 50金币'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '积分明细',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: userStore.pointHistory.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final r = userStore.pointHistory[index];
                    final positive = r.amount >= 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(
                                  r.time,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            positive ? '+${r.amount}' : '${r.amount}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: positive ? AppColors.accentGreen : AppColors.hotPink,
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
        );
      },
    );
  }
}
