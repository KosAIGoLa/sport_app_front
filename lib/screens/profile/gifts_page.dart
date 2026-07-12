import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class GiftsPage extends StatelessWidget {
  const GiftsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final gifts = userStore.gifts;
        final totalCoins =
            gifts.fold<int>(0, (sum, g) => sum + g.coinValue * g.count);

        return ProfileScaffold(
          title: '我的礼物',
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatBlock(label: '收到礼物', value: '${gifts.length} 种'),
                    ),
                    Container(width: 1, height: 36, color: Colors.white24),
                    Expanded(
                      child: _StatBlock(
                        label: '总价值',
                        value: '$totalCoins 币',
                      ),
                    ),
                    Container(width: 1, height: 36, color: Colors.white24),
                    Expanded(
                      child: _StatBlock(
                        label: '总数量',
                        value: '${gifts.fold<int>(0, (s, g) => s + g.count)}',
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: gifts.isEmpty
                    ? const EmptyState(
                        icon: Icons.card_giftcard,
                        message: '还没有收到礼物',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        itemCount: gifts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final g = gifts[index];
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primaryPurple.withValues(alpha: 0.15),
                                      AppColors.hotPink.withValues(alpha: 0.15),
                                    ],
                                  ),
                                ),
                                child: Icon(g.icon, color: AppColors.hotPink),
                              ),
                              title: Text(
                                '${g.name} x${g.count}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '来自 ${g.from} · ${g.time}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                '${g.coinValue * g.count} 币',
                                style: const TextStyle(
                                  color: AppColors.fireOrange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(16),
                                    ),
                                  ),
                                  builder: (ctx) => Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(g.icon, size: 48, color: AppColors.hotPink),
                                        const SizedBox(height: 12),
                                        Text(
                                          g.name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text('数量：${g.count}'),
                                        Text('赠送者：${g.from}'),
                                        Text('时间：${g.time}'),
                                        Text('单价：${g.coinValue} 币'),
                                        Text(
                                          '合计：${g.coinValue * g.count} 币',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.fireOrange,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        FilledButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: AppColors.primaryPurple,
                                            minimumSize: const Size(double.infinity, 44),
                                          ),
                                          child: const Text('知道了'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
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

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12),
        ),
      ],
    );
  }
}
