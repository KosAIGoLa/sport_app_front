import 'package:flutter/material.dart';
import '../core/app_strings.dart';
import '../theme/app_theme.dart';

class DailyTaskFab extends StatelessWidget {
  const DailyTaskFab({
    super.key,
    this.onDailyTask,
    this.onShare,
  });

  final VoidCallback? onDailyTask;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onDailyTask,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.fabGradient,
              boxShadow: AppShadows.fab,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2.5,
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined, color: Colors.white, size: 20),
                SizedBox(height: 1),
                Text(
                  AppStrings.dailyTasks,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onShare,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.fabGradient,
              boxShadow: AppShadows.soft(AppColors.hotPink),
            ),
            child: const Icon(Icons.reply_rounded, color: Colors.white, size: 24),
          ),
        ),
      ],
    );
  }
}
