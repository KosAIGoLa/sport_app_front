import 'package:flutter/material.dart';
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
    (
      '如何观看直播？',
      '在「直播」页选择感兴趣的比赛或主播卡片，点击进入直播间即可观看。支持搜索主播/直播名称。'
    ),
    (
      '如何关注主播？',
      '进入直播间后点击右上角「关注」按钮，也可在「我的-关注」中管理关注列表。'
    ),
    (
      '每日任务如何领取？',
      '完成任务条件后，在「我的-每日任务」中点击「领取」即可获得积分奖励。'
    ),
    (
      '积分和金币有什么区别？',
      '积分通过任务、竞猜等获得，可兑换金币；金币用于直播间礼物等消费，可通过充值或兑换获得。'
    ),
    (
      '竞猜失败会退还积分吗？',
      '竞猜投注后积分立即扣除。若竞猜成功按赔率返还；失败则不退还投注积分。'
    ),
    (
      '如何联系客服？',
      '可在本页「意见反馈」提交问题，我们会在 1-2 个工作日内回复。也可发送邮件至 support@sport.demo。'
    ),
  ];

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScaffold(
      title: '帮助与反馈',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: _TabBtn(
                    label: '常见问题',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TabBtn(
                    label: '意见反馈',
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
          '请描述你遇到的问题或建议',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _feedbackCtrl,
          maxLines: 6,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: '例如：直播卡顿、页面显示异常、功能建议…',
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
              showAppSnack(context, '请填写反馈内容');
              return;
            }
            if (text.length < 5) {
              showAppSnack(context, '反馈内容至少 5 个字');
              return;
            }
            _feedbackCtrl.clear();
            showAppSnack(context, '反馈已提交，感谢你的意见！');
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryPurple,
            minimumSize: const Size(double.infinity, 48),
          ),
          child: const Text('提交反馈'),
        ),
        const SizedBox(height: 24),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: const ListTile(
            leading: Icon(Icons.email_outlined, color: AppColors.primaryPurple),
            title: Text('客服邮箱'),
            subtitle: Text('support@sport.demo'),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: const ListTile(
            leading: Icon(Icons.phone_outlined, color: AppColors.primaryPurple),
            title: Text('客服热线'),
            subtitle: Text('400-888-6666（工作日 9:00-18:00）'),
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
      title: '关于我们',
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
              '体育直播',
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
              '体育直播是一款面向体育爱好者的赛事直播与社区应用，'
              '覆盖足球、篮球、电竞等多种赛事，提供直播观看、赛程查询、'
              '竞猜互动与社区交流等功能。',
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
                  title: const Text('用户协议'),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => _openDoc(context, '用户协议', _userAgreement),
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text('隐私政策'),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => _openDoc(context, '隐私政策', _privacy),
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text('开源许可'),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: '体育直播',
                      applicationVersion: '1.0.0',
                    );
                  },
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  title: const Text('检查更新'),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.tabInactive),
                  onTap: () => showAppSnack(context, '已是最新版本 1.0.0'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              '© 2026 体育直播 Demo\nAll Rights Reserved',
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

const _userAgreement = '''
用户协议

欢迎使用「体育直播」应用。在使用本应用前，请仔细阅读本协议。

1. 服务说明
本应用提供体育赛事相关的直播展示、赛程信息、社区交流等功能。演示版本中的数据均为模拟数据。

2. 账号规范
用户应妥善保管账号信息，不得利用本应用从事违法违规活动。

3. 内容规范
用户在直播间、社区发布的内容应遵守法律法规及公序良俗。

4. 知识产权
本应用的界面设计、文案、商标等均受法律保护。

5. 免责声明
演示版本不提供真实支付与直播服务，相关功能仅供界面与交互演示。

6. 协议变更
我们保留适时修改本协议的权利，修改后将在应用内公示。
''';

const _privacy = '''
隐私政策

我们重视你的隐私。本政策说明演示版如何处理信息。

1. 信息收集
演示版在本地模拟用户资料、观看历史、任务进度等，默认不上传至服务器。

2. 信息使用
本地数据仅用于展示个人中心、任务、钱包等功能演示。

3. 信息共享
演示版不会向第三方共享你的个人信息。

4. 数据存储
数据保存在应用运行内存中，卸载或重启后可能重置为默认 mock 状态。

5. 权限说明
如未来接入真实直播，可能申请网络、存储等权限，届时会单独说明用途。

6. 联系我们
如有隐私相关问题，请通过「帮助与反馈」联系我们。
''';
