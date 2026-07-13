import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../data/mock_data.dart';
import '../data/user_store.dart';
import '../theme/app_theme.dart';
import 'profile_scaffold.dart';

class UpcomingMatchList extends StatelessWidget {
  const UpcomingMatchList({
    super.key,
    required this.matches,
    this.onOpenMatch,
    this.emptyLabel = AppStrings.noUpcomingMatches,
  });

  final List<UpcomingMatch> matches;
  final ValueChanged<UpcomingMatch>? onOpenMatch;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_busy_rounded,
                size: 28,
                color: AppColors.tabInactive.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 8),
              Text(
                emptyLabel,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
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
  const UpcomingMatchCard({super.key, required this.match, this.onTap});

  final UpcomingMatch match;
  final VoidCallback? onTap;

  bool get _isWorldCup => match.isWorldCup;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final reserved = userStore.isMatchReserved(match.id);
        final accent = _isWorldCup
            ? const Color(0xFF059669)
            : AppColors.primaryPurple;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Ink(
              width: 186,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: reserved
                      ? accent.withValues(alpha: 0.35)
                      : AppColors.borderLight,
                  width: reserved ? 1.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (reserved ? accent : const Color(0xFF0F172A))
                        .withValues(alpha: reserved ? 0.12 : 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                    spreadRadius: -3,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isWorldCup
                            ? [const Color(0xFFECFDF5), const Color(0xFFD1FAE5)]
                            : [
                                const Color(0xFFF5F3FF),
                                const Color(0xFFEDE9FE),
                              ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.lg - 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            _isWorldCup
                                ? Icons.emoji_events_rounded
                                : Icons.sports_rounded,
                            size: 12,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            match.league,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: accent.withValues(alpha: 0.95),
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                        if (reserved)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_active_rounded,
                                  size: 11,
                                  color: accent,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  AppStrings.reserved,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Teams + VS
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TeamBlock(
                              flag: match.homeFlag,
                              name: match.home,
                              align: CrossAxisAlignment.center,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withValues(alpha: 0.1),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Text(
                                    'VS',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: accent,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: _TeamBlock(
                              flag: match.awayFlag,
                              name: match.away,
                              align: CrossAxisAlignment.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Time + reserve
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgGrey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${match.date}  ${match.time}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ReserveButton(
                          reserved: reserved,
                          accent: accent,
                          onTap: () {
                            final nowReserved = userStore.toggleMatchReserve(
                              match.id,
                            );
                            showAppSnack(
                              context,
                              nowReserved
                                  ? AppStrings.reservedMatch(
                                      match.home,
                                      match.away,
                                    )
                                  : AppStrings.cancelReservation,
                            );
                          },
                        ),
                      ],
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

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({
    required this.flag,
    required this.name,
    required this.align,
  });

  final String flag;
  final String name;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: align,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.bgGrey,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Text(flag, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppColors.textPrimary,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

class _ReserveButton extends StatelessWidget {
  const _ReserveButton({
    required this.reserved,
    required this.accent,
    required this.onTap,
  });

  final bool reserved;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: reserved
                ? null
                : LinearGradient(
                    colors: [accent, Color.lerp(accent, Colors.black, 0.12)!],
                  ),
            color: reserved ? accent.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(10),
            border: reserved
                ? Border.all(color: accent.withValues(alpha: 0.35))
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                reserved
                    ? Icons.check_rounded
                    : Icons.notifications_none_rounded,
                size: 14,
                color: reserved ? accent : Colors.white,
              ),
              const SizedBox(width: 3),
              Text(
                reserved ? AppStrings.reserved : AppStrings.reserve,
                style: TextStyle(
                  color: reserved ? accent : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
