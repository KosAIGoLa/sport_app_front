import 'package:flutter/material.dart';
import '../../core/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_scaffold.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final _feedbackCtrl = TextEditingController();
  int _tab = 0; // 0 FAQ  1 feedback

  static const _faqs = [
    (AppStrings.faqWatchLiveQuestion, AppStrings.faqWatchLiveAnswer),
    (AppStrings.faqFollowHostQuestion, AppStrings.faqFollowHostAnswer),
    (AppStrings.faqDailyTaskQuestion, AppStrings.faqDailyTaskAnswer),
    (AppStrings.faqPointsCoinsQuestion, AppStrings.faqPointsCoinsAnswer),
    (AppStrings.faqBetRefundQuestion, AppStrings.faqBetRefundAnswer),
    (AppStrings.faqContactQuestion, AppStrings.faqContactAnswer),
  ];

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScaffold(
      title: AppStrings.helpFeedback,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: _TabBtn(
                    label: AppStrings.commonQuestions,
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TabBtn(
                    label: AppStrings.feedback,
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 0 ? _buildFaq() : _buildFeedback(),
          ),
        ],
      ),
    );
  }

  Widget _buildFaq() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _faqs.length,
      itemBuilder: (context, index) {
        final faq = _faqs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            title: Text(
              faq.$1,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            children: [
              Text(
                faq.$2,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedback() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          AppStrings.feedbackPrompt,
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _feedbackCtrl,
          maxLines: 6,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: AppStrings.feedbackHint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            final text = _feedbackCtrl.text.trim();
            if (text.isEmpty) {
              showAppSnack(context, AppStrings.feedbackEmpty);
              return;
            }
            if (text.length < 5) {
              showAppSnack(context, AppStrings.feedbackTooShort);
              return;
            }
            _feedbackCtrl.clear();
            showAppSnack(context, AppStrings.feedbackSubmitted);
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryPurple,
            minimumSize: const Size(double.infinity, 48),
          ),
          child: const Text(AppStrings.submitFeedback),
        ),
        const SizedBox(height: 24),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: const ListTile(
            leading: Icon(Icons.email_outlined, color: AppColors.primaryPurple),
            title: Text(AppStrings.customerServiceEmail),
            subtitle: Text(AppStrings.emailValue),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: const ListTile(
            leading: Icon(Icons.phone_outlined, color: AppColors.primaryPurple),
            title: Text(AppStrings.customerServiceHotline),
            subtitle: Text(AppStrings.hotlineValue),
          ),
        ),
      ],
    );
  }
}

class _TabBtn extends StatelessWidget {
  const _TabBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryPurple : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileScaffold(
      title: AppStrings.aboutUs,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppColors.headerGradient,
              ),
              child: const Icon(Icons.sports_soccer, color: Colors.white, size: 44),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              AppStrings.appName,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Version 1.0.0 (1)',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              AppStrings.aboutAppDescription,
              style: TextStyle(
                fontSize: 14,
                height: 1.55,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  title: const Text(AppStrings.userAgreement),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => _openDoc(context, AppStrings.userAgreement, AppStrings.userAgreementText),
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text(AppStrings.privacyPolicy),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => _openDoc(context, AppStrings.privacyPolicy, AppStrings.privacyPolicyText),
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text(AppStrings.openSourceLicense),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: AppStrings.appName,
                      applicationVersion: '1.0.0',
                    );
                  },
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text(AppStrings.checkUpdate),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => showAppSnack(context, AppStrings.alreadyLatestVersion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              AppStrings.copyright,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.tabInactive, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  void _openDoc(BuildContext context, String title, String body) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScaffold(
          title: title,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(
              body,
              style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
