import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  static const _posts = [
    (
      '世界杯前瞻',
      '西班牙本届大赛状态火热，沙特能否再爆冷？',
      '128 评论 · 2.3k 赞',
      Color(0xFF6B1FE8),
    ),
    (
      '电竞区',
      'T1 决赛夜，你更看好谁？投票走起',
      '89 评论 · 1.1k 赞',
      Color(0xFFE0AA3E),
    ),
    (
      '足球集锦',
      '本周五大联赛十佳球，你的第一名是？',
      '56 评论 · 980 赞',
      Color(0xFF39E75F),
    ),
    (
      '篮球闲聊',
      '湖人客场挑战勇士，紫金军团能否取胜',
      '201 评论 · 3.4k 赞',
      Color(0xFF552583),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      body: Column(
        children: [
          GradientHeader(
            child: const Column(
              children: [
                SizedBox(height: 12),
                Text(
                  '社区',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              itemCount: _posts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final p = _posts[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: AppShadows.card,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 108,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              p.$4,
                              p.$4.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.$1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                            shadows: [
                              Shadow(blurRadius: 8, color: Colors.black26),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.$2,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                                letterSpacing: -0.15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.$3,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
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
  }
}
