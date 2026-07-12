import 'package:flutter/material.dart';
import '../../data/user_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;
  late String _gender;
  late String _region;

  static const _regions = ['北京', '上海', '广州', '深圳', '杭州', '成都', '其他'];

  @override
  void initState() {
    super.initState();
    final p = userStore.profile;
    _nameCtrl = TextEditingController(text: p.nickname);
    _bioCtrl = TextEditingController(text: p.bio);
    _gender = p.gender;
    _region = p.region;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      showAppSnack(context, '昵称不能为空');
      return;
    }
    if (name.length > 16) {
      showAppSnack(context, '昵称最多 16 个字符');
      return;
    }
    userStore.updateProfile(
      nickname: name,
      bio: _bioCtrl.text.trim(),
      gender: _gender,
      region: _region,
    );
    showAppSnack(context, '资料已保存');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScaffold(
      title: '编辑资料',
      actions: [
        TextButton(
          onPressed: _save,
          child: const Text(
            '保存',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryPurple, width: 2),
                    gradient: const LinearGradient(
                      colors: [AppColors.softPink, AppColors.primaryPurple],
                    ),
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 48),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => showAppSnack(context, '头像上传功能演示：已选择默认头像'),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.hotPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'ID: ${userStore.profile.userId}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          _Field(
            label: '昵称',
            child: TextField(
              controller: _nameCtrl,
              maxLength: 16,
              decoration: _inputDeco('请输入昵称'),
            ),
          ),
          _Field(
            label: '个性签名',
            child: TextField(
              controller: _bioCtrl,
              maxLength: 60,
              maxLines: 3,
              decoration: _inputDeco('介绍一下自己'),
            ),
          ),
          _Field(
            label: '性别',
            child: Row(
              children: [
                for (final g in ['男', '女', '保密']) ...[
                  ChoiceChip(
                    label: Text(g),
                    selected: _gender == g,
                    selectedColor: AppColors.primaryPurple.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: _gender == g ? AppColors.primaryPurple : AppColors.textPrimary,
                      fontWeight: _gender == g ? FontWeight.w600 : FontWeight.w400,
                    ),
                    onSelected: (_) => setState(() => _gender = g),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          _Field(
            label: '地区',
            child: DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _regions.contains(_region) ? _region : '其他',
              decoration: _inputDeco(null),
              items: _regions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _region = v);
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String? hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
