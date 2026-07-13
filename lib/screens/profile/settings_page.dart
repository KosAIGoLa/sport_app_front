import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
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
          title: AppStrings.settings,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              _Section(
                title: AppStrings.messageNotification,
                children: [
                  _SwitchTile(
                    title: AppStrings.pushNotification,
                    subtitle: AppStrings.pushNotificationDesc,
                    value: s.pushEnabled,
                    onChanged: (v) => userStore.updateSettings((x) => x.pushEnabled = v),
                  ),
                  _SwitchTile(
                    title: AppStrings.matchReminder,
                    subtitle: AppStrings.matchReminderDesc,
                    value: s.matchReminder,
                    onChanged: (v) => userStore.updateSettings((x) => x.matchReminder = v),
                  ),
                  _SwitchTile(
                    title: AppStrings.hostLiveReminder,
                    subtitle: AppStrings.hostLiveReminderDesc,
                    value: s.hostNotify,
                    onChanged: (v) => userStore.updateSettings((x) => x.hostNotify = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: AppStrings.playbackDisplay,
                children: [
                  _SwitchTile(
                    title: AppStrings.autoPlay,
                    subtitle: AppStrings.autoPlayDesc,
                    value: s.autoPlay,
                    onChanged: (v) => userStore.updateSettings((x) => x.autoPlay = v),
                  ),
                  _SwitchTile(
                    title: AppStrings.darkMode,
                    subtitle: AppStrings.darkModeDesc,
                    value: s.darkMode,
                    onChanged: (v) {
                      userStore.updateSettings((x) => x.darkMode = v);
                      showAppSnack(
                        context,
                        v ? AppStrings.darkModeEnabled : AppStrings.darkModeDisabled,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: AppStrings.general,
                children: [
                  ListTile(
                    title: const Text(AppStrings.clearCache),
                    subtitle: const Text(AppStrings.clearCacheDesc),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                    onTap: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: AppStrings.clearCache,
                        content: AppStrings.clearCacheConfirm,
                      );
                      if (!context.mounted) return;
                      if (ok) {
                        userStore.clearCache();
                        showAppSnack(context, AppStrings.cacheCleared);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text(AppStrings.checkUpdate),
                    subtitle: const Text(AppStrings.currentVersion),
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
                                  Text(AppStrings.checkingUpdate),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                      await Future<void>.delayed(const Duration(milliseconds: 900));
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      showAppSnack(context, AppStrings.alreadyLatestVersion);
                    },
                  ),
                  ListTile(
                    title: const Text(AppStrings.accountSecurity),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                    onTap: () => showAppSnack(context, AppStrings.phoneBound),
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
                      title: AppStrings.logout,
                      content: AppStrings.logoutConfirm,
                      confirmText: AppStrings.logoutConfirmButton,
                    );
                    if (!context.mounted) return;
                    if (ok) {
                      showAppSnack(context, AppStrings.loggedOut);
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
                  child: const Text(
                    AppStrings.logout,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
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
