import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/theme/app_theme.dart';
import '../../common/widgets/status_badge.dart';
import '../../common/utils/helpers.dart';
import '../../database/app_database.dart';
import '../../services/local_providers.dart';
import '../chat/chat_page.dart';
import 'agent_edit_page.dart';

final agentListProvider = FutureProvider<List<AgentRow>>((ref) async {
  return ref.read(agentRepositoryProvider).list();
});

class AgentListPage extends ConsumerWidget {
  const AgentListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentsAsync = ref.watch(agentListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Agent')),
      body: agentsAsync.when(
        data: (agents) => agents.isEmpty
            ? Center(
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
                      child: const Icon(Icons.smart_toy_outlined,
                          size: 32, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 16),
                    const Text('暂无 Agent',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('点击下方按钮创建第一个 Agent',
                        style: TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary)),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(agentListProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  cacheExtent: 500,
                  itemCount: agents.length,
                  itemBuilder: (ctx, i) => RepaintBoundary(
                    child: _AgentCard(
                      key: ValueKey(agents[i].id),
                      agent: agents[i],
                      onTap: () =>
                          _showEditDialog(context, ref, agent: agents[i]),
                      onChat: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatPageShell(agentId: agents[i].id),
                        ),
                      ),
                      onDelete: () => _deleteAgent(context, ref, agents[i]),
                    ),
                  ),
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
              const Text('加载失败',
                  style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(agentListProvider),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context, ref),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Future<void> _deleteAgent(
    BuildContext context,
    WidgetRef ref,
    AgentRow agent,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除 Agent'),
        content: Text('确定删除 "${agent.name}" 吗？此操作不可撤销。'),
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
        await ref.read(agentRepositoryProvider).delete(agent.id);
        ref.invalidate(agentListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref, {
    AgentRow? agent,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AgentEditPage(agent: agent),
      ),
    );
    ref.invalidate(agentListProvider);
  }
}

class _AgentCard extends StatelessWidget {
  final AgentRow agent;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final VoidCallback onDelete;

  const _AgentCard({
    super.key,
    required this.agent,
    required this.onTap,
    required this.onChat,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.smart_toy,
                        color: AppTheme.primaryColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          agent.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (agent.role.isNotEmpty)
                          Text(
                            agent.role,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  StatusBadge(
                      status: agent.enabled ? 'enabled' : 'disabled'),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') onTap();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('编辑')),
                      PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                ],
              ),
              if (agent.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  agent.description,
                  style: const TextStyle(
                      fontSize: 14, color: AppTheme.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.access_time,
                      size: 14, color: AppTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    '创建于 ${formatDateTime(agent.createdAt.toIso8601String())}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textTertiary,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: onChat,
                    icon: const Icon(Icons.chat, size: 16),
                    label: const Text('对话'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatPageShell extends StatelessWidget {
  final int agentId;
  const ChatPageShell({super.key, required this.agentId});

  @override
  Widget build(BuildContext context) {
    return ChatPage(agentId: agentId);
  }
}
