import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        return ProfileScaffold(
          title: '钱包',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('余额（元）', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 6),
                    Text(
                      userStore.balance.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '金币：${userStore.coins}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _showRecharge(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primaryPurple,
                            ),
                            child: const Text('充值'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showWithdraw(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white70),
                            ),
                            child: const Text('提现'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '金币套餐',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  _CoinPack(coins: 60, price: 6),
                  _CoinPack(coins: 300, price: 30, tag: '热销'),
                  _CoinPack(coins: 680, price: 68),
                  _CoinPack(coins: 1280, price: 128, tag: '超值'),
                  _CoinPack(coins: 3280, price: 328),
                  _CoinPack(coins: 6480, price: 648),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                '交易记录',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < userStore.walletTxs.length; i++) ...[
                      _TxTile(tx: userStore.walletTxs[i]),
                      if (i < userStore.walletTxs.length - 1)
                        const Divider(height: 1, indent: 16),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRecharge(BuildContext context) {
    final amounts = [10.0, 30.0, 50.0, 100.0, 200.0, 500.0];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '选择充值金额',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final a in amounts)
                    ActionChip(
                      label: Text('¥${a.toStringAsFixed(0)}'),
                      onPressed: () {
                        userStore.recharge(a);
                        Navigator.pop(ctx);
                        showAppSnack(context, '充值成功 ¥${a.toStringAsFixed(0)}');
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showWithdraw(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('提现'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('可提现余额：¥${userStore.balance.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: '提现金额',
                prefixText: '¥ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(ctrl.text) ?? 0;
              if (amount <= 0) {
                showAppSnack(ctx, '请输入有效金额');
                return;
              }
              if (amount > userStore.balance) {
                showAppSnack(ctx, '余额不足');
                return;
              }
              userStore.withdraw(amount);
              Navigator.pop(ctx);
              showAppSnack(context, '提现申请已提交 ¥${amount.toStringAsFixed(2)}');
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.hotPink),
            child: const Text('确认'),
          ),
        ],
      ),
    ).whenComplete(ctrl.dispose);
  }
}

class _CoinPack extends StatelessWidget {
  const _CoinPack({required this.coins, required this.price, this.tag});

  final int coins;
  final double price;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (userStore.balance < price) {
            showAppSnack(context, '余额不足，请先充值');
            return;
          }
          showConfirmDialog(
            context,
            title: '购买金币',
            content: '确认花费 ¥${price.toStringAsFixed(0)} 购买 $coins 金币？',
            confirmText: '购买',
          ).then((ok) {
            if (ok) {
              userStore.buyCoins(coins, price);
              if (context.mounted) {
                showAppSnack(context, '购买成功 +$coins 金币');
              }
            }
          });
        },
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: Color(0xFFFFB300), size: 28),
                  const SizedBox(height: 4),
                  Text(
                    '$coins',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text(
                    '¥${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (tag != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: const BoxDecoration(
                    color: AppColors.hotPink,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                  child: Text(
                    tag!,
                    style: const TextStyle(color: Colors.white, fontSize: 9),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx});

  final WalletTx tx;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(tx.time, style: const TextStyle(fontSize: 12)),
      trailing: Text(
        tx.isIncome
            ? '+${tx.amount.toStringAsFixed(2)}'
            : tx.amount.toStringAsFixed(2),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: tx.isIncome ? AppColors.accentGreen : AppColors.textPrimary,
        ),
      ),
    );
  }
}
