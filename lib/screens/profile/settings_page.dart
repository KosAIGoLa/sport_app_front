import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final s = userStore.settings;
        return ProfileScaffold(
          title: '设置',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              _Section(
                title: '消息通知',
                children: [
                  _SwitchTile(
                    title: '推送通知',
                    subtitle: '接收系统与活动推送',
                    value: s.pushEnabled,
                    onChanged: (v) => userStore.updateSettings((x) => x.pushEnabled = v),
                  ),
                  _SwitchTile(
                    title: '比赛提醒',
                    subtitle: '关注的比赛开赛前通知',
                    value: s.matchReminder,
                    onChanged: (v) => userStore.updateSettings((x) => x.matchReminder = v),
                  ),
                  _SwitchTile(
                    title: '主播开播提醒',
                    subtitle: '关注主播开播时通知',
                    value: s.hostNotify,
                    onChanged: (v) => userStore.updateSettings((x) => x.hostNotify = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: '播放与显示',
                children: [
                  _SwitchTile(
                    title: '自动播放',
                    subtitle: '进入直播间自动开始播放',
                    value: s.autoPlay,
                    onChanged: (v) => userStore.updateSettings((x) => x.autoPlay = v),
                  ),
                  _SwitchTile(
                    title: '深色模式',
                    subtitle: '演示开关，暂不影响全局主题',
                    value: s.darkMode,
                    onChanged: (v) {
                      userStore.updateSettings((x) => x.darkMode = v);
                      showAppSnack(context, v ? '已开启深色模式（演示）' : '已关闭深色模式');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: '通用',
                children: [
                  ListTile(
                    title: const Text('清除缓存'),
                    subtitle: const Text('清理临时图片与播放缓存'),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                    onTap: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: '清除缓存',
                        content: '确定清除本地缓存吗？不会删除账号数据。',
                      );
                      if (!context.mounted) return;
                      if (ok) {
                        userStore.clearCache();
                        showAppSnack(context, '缓存已清除（约 12.6 MB）');
                      }
                    },
                  ),
                  ListTile(
                    title: const Text('检查更新'),
                    subtitle: const Text('当前版本 1.0.0'),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                    onTap: () async {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => const Center(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(color: AppColors.primaryPurple),
                                  SizedBox(height: 16),
                                  Text('正在检查更新...'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                      await Future<void>.delayed(const Duration(milliseconds: 900));
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      showAppSnack(context, '已是最新版本 1.0.0');
                    },
                  ),
                  ListTile(
                    title: const Text('账号安全'),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                    onTap: () => showAppSnack(context, '已绑定手机 138****8888'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilledButton(
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: '退出登录',
                      content: '确定退出当前账号吗？本地数据将保留。',
                      confirmText: '退出',
                    );
                    if (!context.mounted) return;
                    if (ok) {
                      showAppSnack(context, '已退出登录（演示）');
                      Navigator.pop(context);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.hotPink,
                    minimumSize: const Size(double.infinity, 48),
                    elevation: 0,
                    side: const BorderSide(color: Color(0xFFFFD0DE)),
                  ),
                  child: const Text('退出登录', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      value: value,
      activeThumbColor: AppColors.hotPink,
      onChanged: onChanged,
    );
  }
}
