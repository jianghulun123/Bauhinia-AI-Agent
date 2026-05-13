import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/theme/app_theme.dart';
import '../../common/widgets/status_badge.dart';
import '../../database/app_database.dart';
import '../../services/local_providers.dart';

final workflowListProvider = FutureProvider<List<WorkflowRow>>((ref) async {
  return ref.read(workflowServiceProvider).list();
});

class WorkflowListPage extends ConsumerWidget {
  const WorkflowListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflowsAsync = ref.watch(workflowListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Workflow')),
      body: workflowsAsync.when(
        data: (workflows) => workflows.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.account_tree_outlined,
                          size: 32, color: AppTheme.successColor),
                    ),
                    const SizedBox(height: 16),
                    const Text('暂无 Workflow',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('创建多步骤串联执行流程',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary)),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(workflowListProvider),
                child: ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  cacheExtent: 500,
                  itemCount: workflows.length,
                  itemBuilder: (ctx, i) => RepaintBoundary(
                    child: _WorkflowCard(
                      key: ValueKey(workflows[i].id),
                      workflow: workflows[i],
                    ),
                  ),
                ),
              ),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text('加载失败: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Future<void> _showCreateDialog(
      BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final stepsCtrl = TextEditingController(text: '[]');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建 Workflow'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: '名称'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration:
                    const InputDecoration(labelText: '描述'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stepsCtrl,
                decoration: const InputDecoration(
                  labelText: '步骤 (JSON)',
                  hintText:
                      '[{"type":"skill","skill_id":1}]',
                ),
                maxLines: 4,
                style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('创建'),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await ref.read(workflowServiceProvider).create(
              name: nameCtrl.text,
              description: descCtrl.text,
              steps: stepsCtrl.text,
            );
        ref.invalidate(workflowListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('创建失败: $e')));
        }
      }
    }
  }
}

class _WorkflowCard extends ConsumerWidget {
  final WorkflowRow workflow;

  const _WorkflowCard({super.key, required this.workflow});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_tree,
                    color: AppTheme.successColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workflow.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (workflow.description.isNotEmpty)
                      Text(
                        workflow.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              StatusBadge(
                status: workflow.enabled
                    ? 'enabled'
                    : 'disabled',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _runWorkflow(
                      context, ref, workflow),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('执行'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(
                        color: AppTheme.borderColor),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 18),
                onPressed: () => _deleteWorkflow(
                    context, ref, workflow),
                color: AppTheme.errorColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _runWorkflow(
    BuildContext context,
    WidgetRef ref,
    WorkflowRow workflow,
  ) async {
    try {
      final result = await ref
          .read(workflowServiceProvider)
          .run(workflow.id);

      if (!context.mounted) return;

      if (result.success) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('执行成功'),
            content: SingleChildScrollView(
              child: Text(
                result.output,
                style: const TextStyle(
                    fontSize: 14, height: 1.5),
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
      } else if (result.error == 'confirmation required') {
        final resume = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('需要确认'),
            content: Text(
                '步骤 ${result.abortStep + 1}: ${result.error}'),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(ctx, false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pop(ctx, true),
                child: const Text('确认继续'),
              ),
            ],
          ),
        );

        if (resume == true && context.mounted) {
          try {
            final resumeResult = await ref
                .read(workflowServiceProvider)
                .resume(workflow.id,
                    fromStep: result.abortStep);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(resumeResult.success
                      ? '执行完成'
                      : '执行失败: ${resumeResult.error}'),
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('恢复执行失败: $e')));
            }
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('执行失败: ${result.error}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('执行失败: $e')));
      }
    }
  }

  Future<void> _deleteWorkflow(
    BuildContext context,
    WidgetRef ref,
    WorkflowRow workflow,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除 Workflow'),
        content:
            Text('确定删除 "${workflow.name}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref
            .read(workflowServiceProvider)
            .delete(workflow.id);
        ref.invalidate(workflowListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }
}
