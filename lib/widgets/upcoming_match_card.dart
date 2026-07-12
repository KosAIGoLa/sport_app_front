import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../data/user_store.dart';
import '../theme/app_theme.dart';
import 'profile_scaffold.dart';

class UpcomingMatchList extends StatelessWidget {
  const UpcomingMatchList({
    super.key,
    required this.matches,
    this.onOpenMatch,
  });

  final List<UpcomingMatch> matches;
  final ValueChanged<UpcomingMatch>? onOpenMatch;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: matches.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          return UpcomingMatchCard(
            match: matches[index],
            onTap: () => onOpenMatch?.call(matches[index]),
          );
        },
      ),
    );
  }
}

class UpcomingMatchCard extends StatelessWidget {
  const UpcomingMatchCard({
    super.key,
    required this.match,
    this.onTap,
  });

  final UpcomingMatch match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final reserved = userStore.isMatchReserved(match.id);
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              width: 172,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 10),
                            color: AppColors.borderLight,
                            child: Text(
                              match.league,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            final nowReserved =
                                userStore.toggleMatchReserve(match.id);
                            showAppSnack(
                              context,
                              nowReserved
                                  ? '已预约 ${match.home} vs ${match.away}'
                                  : '已取消预约',
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 50,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: reserved
                                  ? AppColors.headerGradientSoft
                                  : AppColors.fabGradient,
                            ),
                            child: Text(
                              reserved ? '已约' : '预约',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _TeamRow(
                                  flag: match.homeFlag,
                                  name: match.home,
                                ),
                                const SizedBox(height: 8),
                                _TeamRow(
                                  flag: match.awayFlag,
                                  name: match.away,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 52,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.borderLight,
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  match.date,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  match.time,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.flag, required this.name});

  final String flag;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(flag, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}
