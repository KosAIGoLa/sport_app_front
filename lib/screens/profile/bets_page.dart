import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class BetsPage extends StatelessWidget {
  const BetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final bets = userStore.bets;
        final pending = bets.where((b) => b.status == 'pending').length;
        final wins = bets.where((b) => b.status == 'win').length;

        return ProfileScaffold(
          title: AppStrings.myBetsTitle,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showNewBet(context),
            backgroundColor: AppColors.hotPink,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(AppStrings.startNewBet, style: TextStyle(color: Colors.white)),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _Mini(
                        label: AppStrings.pointsBalance,
                        value: '${userStore.points}',
                      ),
                    ),
                    Expanded(child: _Mini(label: AppStrings.inProgress, value: '$pending')),
                    Expanded(child: _Mini(label: AppStrings.hit, value: '$wins')),
                  ],
                ),
              ),
              Expanded(
                child: bets.isEmpty
                    ? EmptyState(
                        icon: Icons.emoji_events_outlined,
                        message: AppStrings.noBetsYet,
                        actionLabel: AppStrings.startNewBet,
                        onAction: () => _showNewBet(context),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                        itemCount: bets.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final b = bets[index];
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          b.match,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      _StatusChip(status: b.status),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    AppStrings.predictionWithOdds(
                                      b.prediction,
                                      b.odds,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        AppStrings.stakePoints(b.stake),
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      const Spacer(),
                                      Text(
                                        b.status == 'win'
                                            ? AppStrings.winPoints(b.potentialWin)
                                            : b.status == 'lose'
                                                ? AppStrings.notHit
                                                : AppStrings.expectedWin(b.potentialWin),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: b.status == 'win'
                                              ? AppColors.accentGreen
                                              : b.status == 'lose'
                                                  ? AppColors.hotPink
                                                  : AppColors.primaryPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    b.time,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.tabInactive,
                                    ),
                                  ),
                                ],
                              ),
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

  void _showNewBet(BuildContext context) {
    final matches = [
      ('西班牙 vs 沙特阿拉伯', '主胜', 1.65),
      ('比利时 vs 伊朗', '客胜', 2.40),
      ('湖人 vs 勇士', '主胜', 1.95),
      ('KT vs T1', 'T1 胜', 1.80),
    ];
    var selected = 0;
    var stake = 20;
    final stakeCtrl = TextEditingController(text: '20');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final m = matches[selected];
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    AppStrings.startNewBet,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${AppStrings.availablePoints}${userStore.points}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Text(AppStrings.selectMatch, style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < matches.length; i++)
                        ChoiceChip(
                          label: Text(matches[i].$1, style: const TextStyle(fontSize: 12)),
                          selected: selected == i,
                          selectedColor: AppColors.primaryPurple.withValues(alpha: 0.15),
                          onSelected: (_) => setModal(() => selected = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(AppStrings.predictionOdds(m.$2, m.$3)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: stakeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppStrings.stakeInputLabel,
                      filled: true,
                      fillColor: AppColors.bgGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => stake = int.tryParse(v) ?? 0,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      stake = int.tryParse(stakeCtrl.text) ?? 0;
                      if (stake <= 0) {
                        showAppSnack(ctx, AppStrings.invalidStake);
                        return;
                      }
                      if (stake > userStore.points) {
                        showAppSnack(ctx, AppStrings.insufficientPoints);
                        return;
                      }
                      userStore.addBet(
                        match: m.$1,
                        prediction: m.$2,
                        odds: m.$3.toDouble(),
                        stake: stake,
                      );
                      Navigator.pop(ctx);
                      showAppSnack(context, AppStrings.betSubmitted);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.hotPink,
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    child: const Text(AppStrings.confirmBet),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(stakeCtrl.dispose);
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.label, required this.value});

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
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    late String label;
    switch (status) {
      case 'win':
        bg = AppColors.accentGreen.withValues(alpha: 0.15);
        fg = const Color(0xFF1B8A2E);
        label = AppStrings.hit;
      case 'lose':
        bg = AppColors.hotPink.withValues(alpha: 0.12);
        fg = AppColors.hotPink;
        label = AppStrings.notHit;
      default:
        bg = AppColors.primaryPurple.withValues(alpha: 0.12);
        fg = AppColors.primaryPurple;
        label = AppStrings.inProgress;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
