import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';
import '../live_detail_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 60) return AppStrings.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return AppStrings.hoursAgo(diff.inHours);
    if (diff.inDays == 1) return AppStrings.yesterday;
    return AppStrings.daysAgo(diff.inDays);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final list = userStore.history;
        return ProfileScaffold(
          title: AppStrings.watchHistory,
          actions: [
            if (list.isNotEmpty)
              TextButton(
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: AppStrings.clearHistory,
                    content: AppStrings.clearHistoryConfirm,
                    confirmText: AppStrings.clear,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    userStore.clearHistory();
                    showAppSnack(context, AppStrings.historyCleared);
                  }
                },
                child: const Text(
                  AppStrings.clear,
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
          body: list.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  message: AppStrings.noHistory,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final record = list[index];
                    final s = record.stream;
                    final c0 = s.color0;
                    return Dismissible(
                      key: ValueKey(
                        '${s.id}_${record.watchedAt.millisecondsSinceEpoch}',
                      ),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppColors.hotPink,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        userStore.removeHistory(record);
                        showAppSnack(context, AppStrings.recordDeleted);
                      },
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveDetailPage(stream: s),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Container(
                                  width: 96,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: c0,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${s.homeTeam}\nVS\n${s.awayTeam}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        s.hostName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _formatTime(record.watchedAt),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.tabInactive,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.tabInactive,
                                ),
                              ],
                            ),
                          ),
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
