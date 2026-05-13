import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../common/theme/app_theme.dart';
import 'channel_config_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('系统'),
          const SizedBox(height: 8),
          _buildGroup([
            _settingTile(
              icon: Icons.phone_android,
              title: '本地运行模式',
              subtitle: 'Android 内置 Dart Service，无需 Go Core',
            ),
            _settingTile(
              icon: Icons.storage,
              title: '数据库',
              subtitle: 'SQLite - 紫荆花.sqlite',
            ),
            _settingTile(
              icon: Icons.folder,
              title: '记忆目录',
              subtitle: 'memory/',
            ),
          ]),
          const SizedBox(height: 24),
          _sectionTitle('功能管理'),
          const SizedBox(height: 8),
          _buildGroup([
            _settingTile(
              icon: Icons.smart_toy,
              title: 'Agent 管理',
              subtitle: '创建和管理 AI Agent',
              onTap: () => context.push('/agents'),
            ),
            _settingTile(
              icon: Icons.memory,
              title: '记忆管理',
              subtitle: 'L1/L2/L3 文件化记忆系统',
              onTap: () => context.push('/memories'),
            ),
            _settingTile(
              icon: Icons.build,
              title: 'Skill 系统',
              subtitle: 'Skill Router + 用途表',
              onTap: () => context.push('/skills'),
            ),
            _settingTile(
              icon: Icons.account_tree,
              title: 'Workflow 引擎',
              subtitle: '多步骤串联执行',
              onTap: () => context.push('/workflows'),
            ),
            _settingTile(
              icon: Icons.settings,
              title: 'Shizuku 集成',
              subtitle: 'Android 系统能力桥接',
              onTap: () => context.push('/shizuku'),
            ),
            _settingTile(
              icon: Icons.dns,
              title: '模型渠道',
              subtitle: '渠道 CRUD、连通性测试、模型拉取',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ChannelConfigPage(),
                ),
              ),
            ),
            _settingTile(
              icon: Icons.article_outlined,
              title: '应用日志',
              subtitle: '查看和导出运行日志',
              onTap: () => context.push('/logs'),
            ),
          ]),
          const SizedBox(height: 24),
          _sectionTitle('关于'),
          const SizedBox(height: 8),
          _buildGroup([
            _settingTile(
              icon: Icons.info_outline,
              title: '关于紫荆花',
              subtitle: 'v1.0.0 - 自我进化 AI Agent',
              onTap: () => _showAbout(context),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textTertiary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right,
                  size: 20, color: AppTheme.textTertiary),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('紫荆花'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('版本: 1.0.0'),
            SizedBox(height: 8),
            Text('基于 Flutter、Dart、SQLite 和 Shizuku '
                '构建的自我进化 AI Agent 手机应用。'),
            SizedBox(height: 12),
            Text('技术栈:', style: TextStyle(fontWeight: FontWeight.w600)),
            Text('  - Flutter + Riverpod'),
            Text('  - Dart Service + Drift'),
            Text('  - SQLite'),
            Text('  - Shizuku'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}

