import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/theme/app_theme.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../database/app_database.dart';
import '../../models/shizuku.dart';
import '../../services/local_providers.dart';
import '../../services/shizuku/shizuku_bridge.dart';

final shizukuBridgeProvider =
    Provider<ShizukuBridge>((ref) => ShizukuBridge());

final shizukuStatusProvider =
    FutureProvider<ShizukuStatus>((ref) async {
  final status =
      await ref.read(shizukuBridgeProvider).getStatus();
  if (status.isNotEmpty) {
    return ShizukuStatus.fromJson(status);
  }
  return const ShizukuStatus(
    available: false,
    authorized: false,
    message: 'Shizuku 服务未启动或未安装',
  );
});

final shizukuSkillsProvider = FutureProvider<List<SkillRow>>((ref) async {
  final skills = await ref.read(skillServiceProvider).listSkills();
  return skills
      .where((s) => s.type == 'shizuku' && s.enabled && s.status == 'active')
      .toList();
});

class ShizukuPage extends ConsumerWidget {
  const ShizukuPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(shizukuStatusProvider);
    final skillsAsync = ref.watch(shizukuSkillsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shizuku 能力'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () {
              ref.invalidate(shizukuStatusProvider);
              ref.invalidate(shizukuSkillsProvider);
            },
          ),
        ],
      ),
      body: statusAsync.when(
        data: (status) => skillsAsync.when(
          data: (skills) => _buildContent(context, ref, status, skills),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Text('加载 Skill 失败: $err',
                style: const TextStyle(color: AppTheme.errorColor)),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppTheme.errorColor),
              const SizedBox(height: 12),
              const Text('无法连接 Shizuku 服务',
                  style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(shizukuStatusProvider);
                  ref.invalidate(shizukuSkillsProvider);
                },
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref,
      ShizukuStatus status, List<SkillRow> skills) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusHeader(
            status: status,
            onRequestPermission: () =>
                _requestPermission(context, ref),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  '已注册能力 (${skills.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                status.authorized ? '已授权' : '未授权',
                style: TextStyle(
                  fontSize: 12,
                  color: status.authorized
                      ? AppTheme.successColor
                      : AppTheme.errorColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (skills.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                '暂无已注册的 Shizuku Skill',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textTertiary),
              ),
            )
          else
            ...skills.map((skill) => _SkillCapabilityCard(
                  key: ValueKey(skill.id),
                  skill: skill,
                  onExecute: () =>
                      _executeSkill(context, ref, skill),
                )),
        ],
      ),
    );
  }

  Future<void> _requestPermission(
      BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(shizukuBridgeProvider)
        .requestPermission();
    ref.invalidate(shizukuStatusProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? 'Shizuku 已授权' : '授权失败')),
      );
    }
  }

  Future<void> _executeSkill(
    BuildContext context,
    WidgetRef ref,
    SkillRow skill,
  ) async {
    final confirmed = skill.riskLevel == 'low'
        ? true
        : await ConfirmDialog.show(
            context,
            title: '确认执行',
            message: '确认执行 "${skill.name}"？\n风险等级: ${skill.riskLevel}',
          );
    if (confirmed != true) return;

    try {
      final svc = ref.read(skillServiceProvider);
      final call = await svc.call(
        skill.id,
        confirmed: true,
      );

      if (call.capability.isEmpty) {
        _showResult(context, call.output.isNotEmpty ? call.output : '执行完成（无返回值）');
        return;
      }

      // 需要通过 Android Bridge 执行
      final bridge = ref.read(shizukuBridgeProvider);
      final result =
          await _executeBridge(bridge, call.capability, call.params);
      final success = result != null;

      await svc.updateExecutionLog(
        call.executionLogId,
        success: success,
        output: result?.toString() ?? '',
        error: success ? '' : '执行失败或返回空结果',
      );

      if (context.mounted) {
        _showResult(context, result?.toString() ?? '执行完成');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('执行失败: $e')));
      }
    }
  }

  Future<Object?> _executeBridge(
      ShizukuBridge bridge, String capability,
      Map<String, dynamic> params) async {
    switch (capability) {
      case 'package.list':
        final includeSystem =
            params['includeSystemApps'] as bool? ?? false;
        final packages =
            await bridge.listPackages(includeSystem: includeSystem);
        return packages.isNotEmpty ? packages.join('\n') : null;

      case 'package.info':
        final pkg = params['packageName'] as String? ?? '';
        if (pkg.isEmpty) throw ArgumentError('packageName is required');
        final info = await bridge.getPackageInfo(pkg);
        return info.isNotEmpty ? info.toString() : null;

      case 'device.info':
        final info = await bridge.getDeviceInfo();
        return info.isNotEmpty ? info.toString() : null;

      case 'battery.info':
        final info = await bridge.getBatteryInfo();
        return info.isNotEmpty ? info.toString() : null;

      case 'network.info':
        final info = await bridge.getNetworkInfo();
        return info.isNotEmpty ? info.toString() : null;

      case 'storage.info':
        final info = await bridge.getStorageInfo();
        return info.isNotEmpty ? info.toString() : null;

      case 'settings.get':
        final key = params['key'] as String? ?? '';
        if (key.isEmpty) throw ArgumentError('key is required');
        return await bridge.getSystemSetting(key);

      case 'settings.put':
        final key = params['key'] as String? ?? '';
        final value = params['value']?.toString() ?? '';
        if (key.isEmpty) throw ArgumentError('key is required');
        final ok = await bridge.putSystemSetting(key, value);
        return ok ? '设置 $key = $value 成功' : null;

      case 'shell.exec':
        final command = params['command'] as String? ?? '';
        if (command.isEmpty) throw ArgumentError('command is required');
        final output = await bridge.executeShell(command);
        return output.isNotEmpty ? output : '命令已执行（无输出）';

      case 'clipboard.read':
        final text = await bridge.getClipboard();
        return text.isNotEmpty ? text : '剪贴板为空';

      case 'clipboard.write':
        final text = params['text'] as String? ?? '';
        if (text.isEmpty) throw ArgumentError('text is required');
        final ok = await bridge.setClipboard(text);
        return ok ? '已写入剪贴板' : null;

      case 'notification.list':
        final notifs = await bridge.getNotifications();
        if (notifs.isEmpty) return '当前无通知';
        final buf = StringBuffer();
        for (final n in notifs) {
          buf.writeln(
              '- [${n['packageName'] ?? ''}] ${n['title'] ?? ''}: ${n['text'] ?? ''}');
        }
        return buf.toString();

      case 'screenshot.capture':
        final path = await bridge.captureScreenshot();
        return path.isNotEmpty ? '截图已保存: $path' : null;

      case 'app.force_stop':
        final pkg = params['packageName'] as String? ?? '';
        if (pkg.isEmpty) throw ArgumentError('packageName is required');
        final ok = await bridge.forceStopApp(pkg);
        return ok ? '已强制停止 $pkg' : null;

      case 'app.clear_data':
        final pkg = params['packageName'] as String? ?? '';
        if (pkg.isEmpty) throw ArgumentError('packageName is required');
        final ok = await bridge.clearAppData(pkg);
        return ok ? '已清除 $pkg 数据' : null;

      case 'app.uninstall':
        final pkg = params['packageName'] as String? ?? '';
        if (pkg.isEmpty) throw ArgumentError('packageName is required');
        final ok = await bridge.uninstallApp(pkg);
        return ok ? '已卸载 $pkg' : null;

      case 'wifi.toggle':
        final enabled = params['enabled'] as bool? ?? false;
        final ok = await bridge.toggleWifi(enabled);
        return ok ? 'WiFi 已${enabled ? "开启" : "关闭"}' : null;

      case 'bluetooth.toggle':
        final enabled = params['enabled'] as bool? ?? false;
        final ok = await bridge.toggleBluetooth(enabled);
        return ok ? '蓝牙已${enabled ? "开启" : "关闭"}' : null;

      case 'input.tap':
        final x = params['x'] as int? ?? 0;
        final y = params['y'] as int? ?? 0;
        if (x == 0 && y == 0) throw ArgumentError('x, y are required');
        final ok = await bridge.inputTap(x, y);
        return ok ? '已在 ($x, $y) 执行点击' : null;

      case 'input.swipe':
        final x1 = params['x1'] as int? ?? 0;
        final y1 = params['y1'] as int? ?? 0;
        final x2 = params['x2'] as int? ?? 0;
        final y2 = params['y2'] as int? ?? 0;
        final dur = params['durationMs'] as int? ?? 300;
        if (x1 == 0 && y1 == 0) throw ArgumentError('起点坐标不能为空');
        final ok = await bridge.inputSwipe(x1, y1, x2, y2, dur);
        return ok ? '已从 ($x1, $y1) 滑动到 ($x2, $y2)' : null;

      case 'input.text':
        final text = params['text'] as String? ?? '';
        if (text.isEmpty) throw ArgumentError('text is required');
        final ok = await bridge.inputText(text);
        return ok ? '已输入文本: $text' : null;

      case 'input.keyevent':
        final keyCode = params['keyCode'] as int? ?? 0;
        if (keyCode == 0) throw ArgumentError('keyCode is required');
        final ok = await bridge.inputKeyEvent(keyCode);
        return ok ? '已发送按键: keyCode=$keyCode' : null;

      default:
        throw UnsupportedError('不支持的能力: $capability');
    }
  }

  void _showResult(BuildContext context, String result) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('执行结果'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              result,
              style: const TextStyle(
                  fontSize: 13, fontFamily: 'monospace'),
            ),
          ),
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

class _StatusHeader extends StatelessWidget {
  final ShizukuStatus status;
  final VoidCallback onRequestPermission;

  const _StatusHeader({
    required this.status,
    required this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: status.available
                  ? AppTheme.successColor.withAlpha(25)
                  : AppTheme.errorColor.withAlpha(25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              status.available
                  ? Icons.check_circle
                  : Icons.cancel,
              size: 32,
              color: status.available
                  ? AppTheme.successColor
                  : AppTheme.errorColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            status.available ? 'Shizuku 已连接' : 'Shizuku 未连接',
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          _infoRow(
              'UID',
              status.uid.isNotEmpty
                  ? status.uid
                  : 'N/A'),
          _infoRow(
              '模式',
              status.mode.isNotEmpty
                  ? status.mode
                  : 'N/A'),
          _infoRow(
              '版本',
              status.version.isNotEmpty
                  ? status.version
                  : 'N/A'),
          _infoRow('授权',
              status.authorized ? '已授权' : '未授权'),
          if (status.message.isNotEmpty)
            _infoRow('提示', status.message),
          if (status.available && !status.authorized) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onRequestPermission,
              icon: const Icon(Icons.verified_user,
                  size: 18),
              label: const Text('申请 Shizuku 授权'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              label,
              style: const TextStyle(
                  color: AppTheme.textTertiary,
                  fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillCapabilityCard extends StatelessWidget {
  final SkillRow skill;
  final VoidCallback onExecute;

  const _SkillCapabilityCard({
    super.key,
    required this.skill,
    required this.onExecute,
  });

  IconData _iconForCapability(String command) {
    switch (command) {
      case 'package.list':
      case 'package.info':
        return Icons.apps;
      case 'device.info':
        return Icons.phone_android;
      case 'battery.info':
        return Icons.battery_std;
      case 'network.info':
        return Icons.wifi;
      case 'storage.info':
        return Icons.sd_card;
      case 'settings.get':
        return Icons.tune;
      case 'settings.put':
        return Icons.edit;
      case 'shell.exec':
        return Icons.terminal;
      case 'clipboard.read':
        return Icons.content_paste;
      case 'clipboard.write':
        return Icons.content_copy;
      case 'notification.list':
        return Icons.notifications;
      case 'screenshot.capture':
        return Icons.camera_alt;
      case 'app.force_stop':
        return Icons.stop_circle;
      case 'app.clear_data':
        return Icons.delete_sweep;
      case 'app.uninstall':
        return Icons.delete_forever;
      case 'wifi.toggle':
        return Icons.wifi;
      case 'bluetooth.toggle':
        return Icons.bluetooth;
      case 'input.tap':
        return Icons.touch_app;
      case 'input.swipe':
        return Icons.swipe;
      case 'input.text':
        return Icons.keyboard;
      case 'input.keyevent':
        return Icons.smart_button;
      default:
        return Icons.extension;
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskColor = AppTheme.riskColor(skill.riskLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: riskColor.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForCapability(_commandFromSkill(skill)),
              color: riskColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  skill.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: riskColor.withAlpha(20),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              skill.riskLevel,
              style: TextStyle(fontSize: 11, color: riskColor),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.play_circle_outline, size: 28),
            onPressed: onExecute,
            color: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}

String _commandFromSkill(SkillRow skill) {
  try {
    final steps = skill.executionSteps;
    if (steps.isEmpty) return '';
    final list = jsonDecode(steps) as List<dynamic>;
    for (final step in list) {
      if (step is Map<String, dynamic> &&
          step['type'] == 'shizuku' &&
          step['command'] != null) {
        return step['command'] as String;
      }
    }
    return '';
  } catch (_) {
    return '';
  }
}
