import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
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

  static const _regions = AppStrings.regions;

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
      showAppSnack(context, AppStrings.nicknameEmpty);
      return;
    }
    if (name.length > 16) {
      showAppSnack(context, AppStrings.nicknameTooLong);
      return;
    }
    userStore.updateProfile(
      nickname: name,
      bio: _bioCtrl.text.trim(),
      gender: _gender,
      region: _region,
    );
    showAppSnack(context, AppStrings.profileSaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScaffold(
      title: AppStrings.editProfile,
      actions: [
        TextButton(
          onPressed: _save,
          child: const Text(
            AppStrings.save,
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
                    color: AppColors.primaryPurple,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () =>
                        showAppSnack(context, AppStrings.avatarUploadDemo),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.hotPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 14,
                      ),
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
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _Field(
            label: AppStrings.nicknameLabel,
            child: TextField(
              controller: _nameCtrl,
              maxLength: 16,
              decoration: _inputDeco(AppStrings.nicknameHint),
            ),
          ),
          _Field(
            label: AppStrings.bioLabel,
            child: TextField(
              controller: _bioCtrl,
              maxLength: 60,
              maxLines: 3,
              decoration: _inputDeco(AppStrings.bioHint),
            ),
          ),
          _Field(
            label: AppStrings.genderLabel,
            child: Row(
              children: [
                for (final g in [
                  AppStrings.male,
                  AppStrings.female,
                  AppStrings.secret,
                ]) ...[
                  ChoiceChip(
                    label: Text(g),
                    selected: _gender == g,
                    selectedColor: AppColors.primaryPurple.withValues(
                      alpha: 0.15,
                    ),
                    labelStyle: TextStyle(
                      color: _gender == g
                          ? AppColors.primaryPurple
                          : AppColors.textPrimary,
                      fontWeight: _gender == g
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                    onSelected: (_) => setState(() => _gender = g),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          _Field(
            label: AppStrings.regionLabel,
            child: DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: _regions.contains(_region)
                  ? _region
                  : AppStrings.regionOther,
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
