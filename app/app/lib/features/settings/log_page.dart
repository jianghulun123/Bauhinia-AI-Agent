import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import '../../common/theme/app_theme.dart';
import '../../services/local_providers.dart';

class LogPage extends ConsumerWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logService = ref.watch(logServiceProvider);
    final logs = logService.logs;

    return Scaffold(
      appBar: AppBar(
        title: Text('应用日志 (${logs.length} 条)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, size: 20),
            tooltip: '导出日志',
            onPressed: () => _exportLogs(context, logService),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: '清空日志',
            onPressed: () {
              logService.clear();
              ref.invalidate(logServiceProvider);
            },
          ),
        ],
      ),
      body: logs.isEmpty
          ? const Center(
              child: Text('暂无日志',
                  style: TextStyle(color: AppTheme.textTertiary, fontSize: 14)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: logs.length,
              itemBuilder: (ctx, i) {
                final entry = logs[logs.length - 1 - i]; // 最新在前
                return _LogEntryTile(entry: entry);
              },
            ),
    );
  }

  Future<void> _exportLogs(BuildContext context, logService) async {
    final text = logService.exportText();
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/zijinghua_log_${DateTime.now().millisecondsSinceEpoch}.txt');
    await file.writeAsString(text);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: '紫荆花应用日志',
    );
  }
}

class _LogEntryTile extends StatelessWidget {
  final dynamic entry;

  const _LogEntryTile({required this.entry});

  Color _levelColor(String level) {
    switch (level) {
      case 'ERROR':
        return AppTheme.errorColor;
      case 'WARN':
        return const Color(0xFFF59E0B);
      case 'DEBUG':
        return AppTheme.textTertiary;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = entry.level as String;
    final category = entry.category as String;
    final message = entry.message as String;
    final timestamp = entry.timestamp as DateTime;
    final detail = entry.detail as Map<String, dynamic>?;

    final timeStr =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.borderLight, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _levelColor(level).withAlpha(25),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(level,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _levelColor(level))),
                ),
                const SizedBox(width: 8),
                Text(category,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500)),
                const Spacer(),
                Text(timeStr,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textTertiary)),
              ],
            ),
            const SizedBox(height: 4),
            Text(message,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textPrimary, height: 1.4)),
            if (detail != null && detail.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(detail.toString(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textTertiary,
                      fontFamily: 'monospace')),
            ],
          ],
        ),
      ),
    );
  }
}
