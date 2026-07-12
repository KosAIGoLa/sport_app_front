import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';
import '../live_detail_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
    if (diff.inHours < 24) return '${diff.inHours} 小时前';
    if (diff.inDays == 1) return '昨天';
    return '${diff.inDays} 天前';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final list = userStore.history;
        return ProfileScaffold(
          title: '观看历史',
          actions: [
            if (list.isNotEmpty)
              TextButton(
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: '清空历史',
                    content: '确定清空全部观看记录吗？',
                    confirmText: '清空',
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    userStore.clearHistory();
                    showAppSnack(context, '观看历史已清空');
                  }
                },
                child: const Text('清空', style: TextStyle(color: Colors.white)),
              ),
          ],
          body: list.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  message: '暂无观看记录',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final record = list[index];
                    final s = record.stream;
                    final c0 = s.thumbnailColors[0];
                    final c1 = s.thumbnailColors.length > 1
                        ? s.thumbnailColors[1]
                        : s.thumbnailColors[0];
                    return Dismissible(
                      key: ValueKey('${s.id}_${record.watchedAt.millisecondsSinceEpoch}'),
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
                        showAppSnack(context, '已删除记录');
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
                                    gradient: LinearGradient(colors: [c0, c1]),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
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
                                const Icon(Icons.chevron_right, color: AppColors.tabInactive),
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
