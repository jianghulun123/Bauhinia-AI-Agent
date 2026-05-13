import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_theme.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../common/widgets/status_badge.dart';
import '../../models/channel.dart';
import '../../models/model_catalog.dart';
import '../../services/local_providers.dart';
import 'channel_edit_page.dart';

final channelListProvider =
    FutureProvider<List<ModelChannel>>((ref) async {
  return ref.read(channelServiceProvider).list();
});

final selectedChannelIdProvider = StateProvider<int?>((ref) => null);

final channelModelsProvider =
    FutureProvider<List<ModelCatalog>>((ref) async {
  final channelId = ref.watch(selectedChannelIdProvider);
  if (channelId == null) return const [];
  return ref.read(modelServiceProvider).listByChannel(channelId);
});

class ChannelConfigPage extends ConsumerWidget {
  const ChannelConfigPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelsAsync = ref.watch(channelListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('渠道与模型配置'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () {
              ref.invalidate(channelListProvider);
              ref.invalidate(channelModelsProvider);
            },
          ),
        ],
      ),
      body: channelsAsync.when(
        data: (channels) => channels.isEmpty
            ? const _EmptyState()
            : RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(channelListProvider);
                  ref.invalidate(channelModelsProvider);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  children: [
                    ...channels.map(
                      (channel) => _ChannelCard(
                        channel: channel,
                        onEdit: () => _showChannelDialog(
                          context,
                          ref,
                          channel: channel,
                        ),
                        onDelete: () =>
                            _deleteChannel(context, ref, channel),
                        onTest: () =>
                            _testChannel(context, ref, channel),
                        onFetchModels: () =>
                            _fetchModels(context, ref, channel),
                        onToggle: (enabled) => _saveChannel(
                          context,
                          ref,
                          _copyChannel(channel, enabled: enabled),
                        ),
                        onModels: () =>
                            _showModels(context, ref, channel),
                      ),
                    ),
                  ],
                ),
              ),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorState(
          message: '加载渠道失败: $err',
          onRetry: () => ref.invalidate(channelListProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showChannelDialog(context, ref),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Future<void> _showChannelDialog(
    BuildContext context,
    WidgetRef ref, {
    ModelChannel? channel,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChannelEditPage(channel: channel),
      ),
    );
    ref.invalidate(channelListProvider);
  }

  Future<void> _saveChannel(
    BuildContext context,
    WidgetRef ref,
    ModelChannel channel,
  ) async {
    try {
      await ref.read(channelServiceProvider).save(channel);
      ref.invalidate(channelListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('渠道已保存')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  Future<void> _deleteChannel(
    BuildContext context,
    WidgetRef ref,
    ModelChannel channel,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: '删除渠道',
      message: '确定删除 "${channel.name}" 吗？关联模型也会被删除。',
    );
    if (confirmed != true) return;

    try {
      await ref.read(channelServiceProvider).delete(channel.id);
      ref.invalidate(channelListProvider);
      ref.invalidate(channelModelsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  Future<void> _testChannel(
    BuildContext context,
    WidgetRef ref,
    ModelChannel channel,
  ) async {
    try {
      final result = await ref
          .read(channelServiceProvider)
          .testConnectivity(channel.id);
      ref.invalidate(channelListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  result['message']?.toString() ?? '测试完成')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('测试失败: $e')),
        );
      }
    }
  }

  Future<void> _fetchModels(
    BuildContext context,
    WidgetRef ref,
    ModelChannel channel,
  ) async {
    try {
      final models = await ref
          .read(channelServiceProvider)
          .fetchModels(channel.id);
      ref.invalidate(channelModelsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已拉取 ${models.length} 个模型')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('拉取失败: $e')),
        );
      }
    }
  }

  void _showModels(
      BuildContext context, WidgetRef ref, ModelChannel channel) {
    ref.read(selectedChannelIdProvider.notifier).state = channel.id;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgPrimary,
      builder: (ctx) => _ModelSheet(channel: channel),
    );
  }

  ModelChannel _copyChannel(ModelChannel channel, {bool? enabled}) {
    return ModelChannel(
      id: channel.id,
      name: channel.name,
      type: channel.type,
      baseUrl: channel.baseUrl,
      apiKeyRef: channel.apiKeyRef,
      enabled: enabled ?? channel.enabled,
      priority: channel.priority,
      timeoutSeconds: channel.timeoutSeconds,
      maxRetries: channel.maxRetries,
      headers: channel.headers,
      extraBody: channel.extraBody,
      disabledParams: channel.disabledParams,
    );
  }
}

class _ChannelCard extends StatelessWidget {
  final ModelChannel channel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTest;
  final VoidCallback onFetchModels;
  final ValueChanged<bool> onToggle;
  final VoidCallback onModels;

  const _ChannelCard({
    required this.channel,
    required this.onEdit,
    required this.onDelete,
    required this.onTest,
    required this.onFetchModels,
    required this.onToggle,
    required this.onModels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border:
            Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.dns,
                    color: AppTheme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${channel.type} · 优先级 ${channel.priority}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                status: channel.enabled
                    ? 'enabled'
                    : 'disabled',
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'edit', child: Text('编辑')),
                  PopupMenuItem(
                      value: 'delete', child: Text('删除')),
                ],
              ),
            ],
          ),
          if (channel.baseUrl.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              channel.baseUrl,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                status: channel.lastTestStatus.isEmpty
                    ? '未测试'
                    : channel.lastTestStatus,
              ),
              FilterChip(
                label: Text(channel.apiKeyRef.isEmpty
                    ? '未配置密钥'
                    : '已配置密钥'),
                selected: channel.apiKeyRef.isNotEmpty,
                onSelected: (_) {},
              ),
              TextButton.icon(
                onPressed: onTest,
                icon: const Icon(Icons.network_check,
                    size: 16),
                label: const Text('测试'),
              ),
              TextButton.icon(
                onPressed: onFetchModels,
                icon: const Icon(Icons.sync, size: 16),
                label: const Text('拉取模型'),
              ),
              TextButton.icon(
                onPressed: onModels,
                icon: const Icon(Icons.view_list, size: 16),
                label: const Text('模型'),
              ),
              Switch(value: channel.enabled, onChanged: onToggle),
            ],
          ),
          if (channel.lastTestMessage.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              channel.lastTestMessage,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _ModelSheet extends ConsumerWidget {
  final ModelChannel channel;

  const _ModelSheet({required this.channel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modelsAsync = ref.watch(channelModelsProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (ctx, controller) => Scaffold(
        appBar: AppBar(
          title: Text('${channel.name} 模型'),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: modelsAsync.when(
          data: (models) => models.isEmpty
              ? const Center(
                  child: Text(
                    '暂无模型，请先拉取或手动添加',
                    style: TextStyle(
                        color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.all(16),
                  itemCount: models.length,
                  itemBuilder: (ctx, index) =>
                      _ModelTile(model: models[index]),
                ),
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (err, _) => _ErrorState(
            message: '加载模型失败: $err',
            onRetry: () =>
                ref.invalidate(channelModelsProvider),
          ),
        ),
      ),
    );
  }
}

class _ModelTile extends ConsumerWidget {
  final ModelCatalog model;

  const _ModelTile({required this.model});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border:
            Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: ListTile(
        title: Text(
          model.displayName.isEmpty
              ? model.providerModelId
              : model.displayName,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary),
        ),
        subtitle: Text(
          '${model.providerModelId}\n来源: ${model.source.isEmpty ? 'manual' : model.source}',
          style: const TextStyle(
              fontSize: 12, color: AppTheme.textSecondary),
        ),
        isThreeLine: true,
        trailing: Wrap(
          spacing: 4,
          children: [
            StatusBadge(
              status: model.enabled ? 'enabled' : 'disabled',
            ),
            IconButton(
              tooltip: '生成测试',
              onPressed: () =>
                  _testModel(context, ref, model),
              icon:
                  const Icon(Icons.play_arrow, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testModel(
    BuildContext context,
    WidgetRef ref,
    ModelCatalog model,
  ) async {
    try {
      final result = await ref
          .read(modelServiceProvider)
          .testGeneration(model.id);
      ref.invalidate(channelModelsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  result['data']?['message']?.toString() ??
                      '测试完成')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('模型测试失败: $e')),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.dns_outlined,
                size: 32, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 16),
          const Text('暂无模型渠道',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          const Text('点击右下角按钮添加',
              style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState(
      {required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline,
              size: 48, color: AppTheme.errorColor),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          ElevatedButton(
              onPressed: onRetry,
              child: const Text('重试')),
        ],
      ),
    );
  }
}
