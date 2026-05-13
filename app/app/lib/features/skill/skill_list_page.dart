import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../common/theme/app_theme.dart';
import '../../common/widgets/status_badge.dart';
import '../../database/app_database.dart';
import '../../services/local/evolution_service.dart';
import '../../services/local_providers.dart';

final skillListProvider = FutureProvider<List<SkillRow>>((ref) async {
  return ref.read(skillServiceProvider).listSkills();
});
final skillUsageProvider = FutureProvider<List<SkillUsageRow>>((ref) async {
  return ref.read(skillServiceProvider).getUsageTable();
});
final pendingReviewProvider = FutureProvider<PendingReview>((ref) async {
  return ref.read(evolutionServiceProvider).getPendingReview();
});

class SkillListPage extends ConsumerWidget {
  const SkillListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skillsAsync = ref.watch(skillListProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.canPop()) {
          context.pop();
        }
      },
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Skill'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Skill 列表'),
              Tab(text: '用途表'),
              Tab(text: '待审核'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SkillListView(skillsAsync: skillsAsync),
            const _UsageTableView(),
            const _PendingReviewView(),
          ],
        ),
        ),
      ),
    );
  }
}

class _SkillListView extends ConsumerWidget {
  final AsyncValue<List<SkillRow>> skillsAsync;

  const _SkillListView({required this.skillsAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return skillsAsync.when(
      data: (skills) => skills.isEmpty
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
                    child: const Icon(Icons.build_outlined,
                        size: 32, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: 16),
                  const Text('暂无 Skill',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(skillListProvider),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                cacheExtent: 500,
                itemCount: skills.length,
                itemBuilder: (ctx, i) => RepaintBoundary(
                  child: _SkillCard(
                    key: ValueKey(skills[i].id),
                    skill: skills[i],
                  ),
                ),
              ),
            ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('加载失败: $err')),
    );
  }
}

class _SkillCard extends ConsumerWidget {
  final SkillRow skill;

  const _SkillCard({super.key, required this.skill});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight, width: 0.5),
      ),
      child: InkWell(
        onTap: () => _showSkillDetail(context, ref, skill),
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _typeIcon(skill.type),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          skill.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (skill.description.isNotEmpty)
                          Text(
                            skill.description,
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
                    status: skill.status.isNotEmpty
                        ? skill.status
                        : (skill.enabled ? 'active' : 'disabled'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.riskColor(skill.riskLevel)
                          .withAlpha(25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '风险: ${skill.riskLevel}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.riskColor(skill.riskLevel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSecondary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '类型: ${skill.type}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (skill.status == 'candidate' ||
                      skill.status == 'pending_review')
                    TextButton(
                      onPressed: () =>
                          _approveSkill(context, ref, skill),
                      child: const Text('审核通过',
                          style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeIcon(String type) {
    final (icon, color) = switch (type) {
      'prompt' => (Icons.text_snippet, AppTheme.primaryColor),
      'local_action' =>
        (Icons.phone_android, AppTheme.secondaryColor),
      'workflow' =>
        (Icons.account_tree, AppTheme.successColor),
      'shizuku' => (Icons.settings, AppTheme.warningColor),
      _ => (Icons.extension, AppTheme.textSecondary),
    };

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Future<void> _showSkillDetail(
    BuildContext context,
    WidgetRef ref,
    SkillRow skill,
  ) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(skill.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  StatusBadge(status: skill.riskLevel),
                  const SizedBox(width: 8),
                  StatusBadge(status: skill.type),
                ],
              ),
              if (skill.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  skill.description,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, height: 1.5),
                ),
              ],
              const SizedBox(height: 16),
              const Text('版本历史',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                '当前版本: v${skill.currentVersion}',
                style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        actions: [
          if (skill.status == 'candidate' ||
              skill.status == 'pending_review') ...[
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _approveSkill(context, ref, skill);
              },
              child: const Text('审核通过'),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<void> _approveSkill(
    BuildContext context,
    WidgetRef ref,
    SkillRow skill,
  ) async {
    try {
      final svc = ref.read(skillServiceProvider);
      await svc.approveCandidate(skill.id);
      await svc.ensureUsageRecord(skill.id);
      ref.invalidate(skillListProvider);
      ref.invalidate(pendingReviewProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Skill 已通过审核')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('操作失败: $e')));
      }
    }
  }
}

class _UsageTableView extends ConsumerWidget {
  const _UsageTableView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageAsync = ref.watch(skillUsageProvider);

    return usageAsync.when(
      data: (usages) => usages.isEmpty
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
                    child: const Icon(Icons.table_chart_outlined,
                        size: 32, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: 16),
                  const Text('暂无用途表',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(skillUsageProvider),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                cacheExtent: 500,
                itemCount: usages.length,
                itemBuilder: (ctx, i) {
                  final usage = usages[i];
                  return RepaintBoundary(
                    key: ValueKey(usage.skillId),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: AppTheme.borderLight, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                usage.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            StatusBadge(
                                status: usage.riskLevel),
                            const SizedBox(width: 6),
                            StatusBadge(
                              status: usage.enabled
                                  ? 'enabled'
                                  : 'disabled',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          usage.purpose,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ));
                },
              ),
            ),
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('加载失败: $err')),
    );
  }
}

class _PendingReviewView extends ConsumerWidget {
  const _PendingReviewView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingReviewProvider);

    return pendingAsync.when(
      data: (pending) {
        final hasSkills = pending.skills.isNotEmpty;
        final hasMemories = pending.memories.isNotEmpty;
        if (!hasSkills && !hasMemories) {
          return Center(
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
                  child: const Icon(Icons.check_circle_outline,
                      size: 32, color: AppTheme.successColor),
                ),
                const SizedBox(height: 16),
                const Text('暂无待审核候选',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                const Text(
                  'Evolution 引擎将自动分析\n执行日志生成候选',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(pendingReviewProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            children: [
              if (hasSkills) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    '待审核 Skill 候选',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                ...pending.skills
                    .map((s) => _PendingSkillCard(skill: s)),
                const SizedBox(height: 16),
              ],
              if (hasMemories) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8, top: 8),
                  child: Text(
                    '待审核记忆候选',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ),
                ...pending.memories
                    .map((m) => _PendingMemoryCard(memory: m)),
              ],
            ],
          ),
        );
      },
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('加载失败: $err')),
    );
  }
}

class _PendingSkillCard extends ConsumerWidget {
  final SkillRow skill;

  const _PendingSkillCard({required this.skill});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: AppTheme.warningColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (skill.description.isNotEmpty)
                      Text(
                        skill.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              StatusBadge(status: skill.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.riskColor(skill.riskLevel)
                      .withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '风险: ${skill.riskLevel}',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.riskColor(skill.riskLevel),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '类型: ${skill.type} | 来源: ${skill.createdBy}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () =>
                    _rejectSkill(context, ref, skill),
                icon: const Icon(Icons.close, size: 14),
                label: const Text('拒绝',
                    style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.red),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () =>
                    _approveSkill(context, ref, skill),
                icon: const Icon(Icons.check, size: 14),
                label: const Text('通过',
                    style: TextStyle(fontSize: 12)),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _approveSkill(
    BuildContext context,
    WidgetRef ref,
    SkillRow skill,
  ) async {
    try {
      final svc = ref.read(skillServiceProvider);
      await svc.approveCandidate(skill.id);
      await svc.ensureUsageRecord(skill.id);
      ref.invalidate(skillListProvider);
      ref.invalidate(pendingReviewProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Skill 候选已审核通过')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('操作失败: $e')));
      }
    }
  }

  Future<void> _rejectSkill(
    BuildContext context,
    WidgetRef ref,
    SkillRow skill,
  ) async {
    try {
      await ref
          .read(skillServiceProvider)
          .rejectCandidate(skill.id);
      ref.invalidate(skillListProvider);
      ref.invalidate(pendingReviewProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Skill 候选已拒绝')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('操作失败: $e')));
      }
    }
  }
}

class _PendingMemoryCard extends ConsumerWidget {
  final MemoryEntryRow memory;

  const _PendingMemoryCard({required this.memory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.memory,
                    color: AppTheme.secondaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      memory.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (memory.summary.isNotEmpty)
                      Text(
                        memory.summary,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              StatusBadge(status: memory.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.bgSecondary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '层级: ${memory.level} | 重要度: ${memory.importance}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () =>
                    _rejectMemory(context, ref, memory),
                icon: const Icon(Icons.close, size: 14),
                label: const Text('拒绝',
                    style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.red),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () =>
                    _approveMemory(context, ref, memory),
                icon: const Icon(Icons.check, size: 14),
                label: const Text('通过',
                    style: TextStyle(fontSize: 12)),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _approveMemory(
    BuildContext context,
    WidgetRef ref,
    MemoryEntryRow memory,
  ) async {
    try {
      await ref
          .read(evolutionServiceProvider)
          .approveMemory(memory.id);
      ref.invalidate(pendingReviewProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('记忆候选已审核通过')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('操作失败: $e')));
      }
    }
  }

  Future<void> _rejectMemory(
    BuildContext context,
    WidgetRef ref,
    MemoryEntryRow memory,
  ) async {
    try {
      await ref
          .read(evolutionServiceProvider)
          .rejectMemory(memory.id);
      ref.invalidate(pendingReviewProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('记忆候选已拒绝')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('操作失败: $e')));
      }
    }
  }
}
