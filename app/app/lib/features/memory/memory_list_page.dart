import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../common/theme/app_theme.dart';
import '../../common/utils/helpers.dart';
import '../../models/memory.dart';
import '../../services/local_providers.dart';

final memoryListProvider = FutureProvider<List<MemoryEntry>>((ref) async {
  return ref.read(memoryServiceProvider).list();
});

class MemoryListPage extends ConsumerStatefulWidget {
  const MemoryListPage({super.key});

  @override
  ConsumerState<MemoryListPage> createState() => _MemoryListPageState();
}

class _MemoryListPageState extends ConsumerState<MemoryListPage> {
  String _filterLevel = '';

  @override
  Widget build(BuildContext context) {
    final memoriesAsync = ref.watch(memoryListProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.canPop()) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('记忆'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined, size: 20),
            tooltip: '清理 L1',
            onPressed: () async {
              try {
                await ref.read(memoryServiceProvider).cleanL1(0);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('L1 已清理')),
                  );
                }
                ref.invalidate(memoryListProvider);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('清理失败: $e')));
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: memoriesAsync.when(
              data: (memories) {
                final filtered = _filterLevel.isEmpty
                    ? memories
                    : memories.where((m) => m.level == _filterLevel).toList();

                if (filtered.isEmpty) {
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
                          child: const Icon(Icons.memory,
                              size: 32, color: AppTheme.primaryColor),
                        ),
                        const SizedBox(height: 16),
                        const Text('暂无记忆',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        const Text('记忆将使 AI 更好地理解你',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(memoryListProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    cacheExtent: 500,
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) => RepaintBoundary(
                      child: _MemoryCard(
                        key: ValueKey(filtered[i].id),
                        memory: filtered[i],
                        onTap: () =>
                            _showMemoryDetail(context, filtered[i]),
                        onDelete: () =>
                            _deleteMemory(context, filtered[i]),
                      ),
                    ),
                  ),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('加载失败: $err',
                    style: const TextStyle(color: AppTheme.errorColor)),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.add, size: 28),
      ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: ['', 'L1', 'L2', 'L3'].map((level) {
          final selected = _filterLevel == level;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(level.isEmpty ? '全部' : level),
              selected: selected,
              onSelected: (_) =>
                  setState(() => _filterLevel = level),
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    var level = 'L2';
    var type = '';
    var importance = 0;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('新建记忆'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration:
                      const InputDecoration(labelText: '标题'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentCtrl,
                  decoration: const InputDecoration(
                    labelText: '内容',
                    hintText: 'Markdown 格式',
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: level,
                  decoration:
                      const InputDecoration(labelText: '层级'),
                  items: const [
                    DropdownMenuItem(
                        value: 'L1', child: Text('L1 - 浅层')),
                    DropdownMenuItem(
                        value: 'L2', child: Text('L2 - 短期')),
                    DropdownMenuItem(
                        value: 'L3', child: Text('L3 - 深层')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => level = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration:
                      const InputDecoration(labelText: '类型'),
                  items: const [
                    DropdownMenuItem(
                        value: '', child: Text('未指定')),
                    DropdownMenuItem(
                        value: 'fact', child: Text('事实')),
                    DropdownMenuItem(
                        value: 'experience', child: Text('经验')),
                    DropdownMenuItem(
                        value: 'preference', child: Text('偏好')),
                    DropdownMenuItem(
                        value: 'constraint', child: Text('约束')),
                    DropdownMenuItem(
                        value: 'identity', child: Text('身份')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => type = v!),
                ),
                const SizedBox(height: 12),
                Slider(
                  value: importance.toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  label: '重要度: $importance',
                  onChanged: (v) =>
                      setDialogState(() => importance = v.round()),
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
      ),
    );

    if (result == true) {
      try {
        await ref.read(memoryServiceProvider).create(
              agentId: 0,
              title: titleCtrl.text,
              content: contentCtrl.text,
              level: level,
              type: type,
              importance: importance,
            );
        ref.invalidate(memoryListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('创建失败: $e')));
        }
      }
    }
  }

  Future<void> _deleteMemory(
      BuildContext context, MemoryEntry memory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除记忆'),
        content: Text('确定删除 "${memory.title}" 吗？'),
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
        await ref.read(memoryServiceProvider).delete(memory.id);
        ref.invalidate(memoryListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  Future<void> _showMemoryDetail(
    BuildContext context,
    MemoryEntry memory,
  ) async {
    try {
      final detail =
          await ref.read(memoryServiceProvider).get(memory.id);
      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(memory.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _infoChip('层级: ${memory.level}'),
                    const SizedBox(width: 8),
                    _infoChip(
                      '类型: ${memory.type.isNotEmpty ? memory.type : "未指定"}',
                    ),
                    const SizedBox(width: 8),
                    _infoChip('重要度: ${memory.importance}'),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('内容:',
                    style:
                        TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    detail?['content'] as String? ??
                        memory.summary,
                    style: const TextStyle(
                        fontSize: 14, height: 1.6),
                  ),
                ),
              ],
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
    } catch (_) {}
  }

  Widget _infoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
            fontSize: 12, color: AppTheme.primaryColor),
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  final MemoryEntry memory;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MemoryCard({
    super.key,
    required this.memory,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final levelColor = switch (memory.level) {
      'L1' => AppTheme.secondaryColor,
      'L2' => AppTheme.primaryColor,
      'L3' => AppTheme.warningColor,
      _ => AppTheme.textSecondary,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: levelColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      memory.level,
                      style: TextStyle(
                        color: levelColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      memory.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: AppTheme.textTertiary,
                  ),
                ],
              ),
              if (memory.summary.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  memory.summary,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Text(
                formatRelativeTime(memory.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
