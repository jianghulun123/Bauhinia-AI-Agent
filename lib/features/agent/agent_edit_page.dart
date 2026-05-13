import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;

import '../../common/theme/app_theme.dart';
import '../../database/app_database.dart';
import '../../services/local_providers.dart';
import 'agent_list_page.dart';

class AgentEditPage extends ConsumerStatefulWidget {
  final AgentRow? agent;
  const AgentEditPage({super.key, this.agent});

  @override
  ConsumerState<AgentEditPage> createState() => _AgentEditPageState();
}

class _AgentEditPageState extends ConsumerState<AgentEditPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _promptCtrl;

  bool _enabled = true;
  bool _thinkingEnabled = false;
  String _thinkingEffort = '';
  int _selectedChannelId = 0;
  int _selectedModelId = 0;
  int _contextMax = 1048576;
  int _outputMax = 131072;
  List<ModelCatalogRow> _channelModels = [];
  List<ModelChannelRow> _enabledChannels = [];

  bool get _isEdit => widget.agent != null;

  @override
  void initState() {
    super.initState();
    final ag = widget.agent;
    _nameCtrl = TextEditingController(text: ag?.name ?? '');
    _descCtrl = TextEditingController(text: ag?.description ?? '');
    _roleCtrl = TextEditingController(text: ag?.role ?? '');
    _promptCtrl = TextEditingController(text: ag?.systemPrompt ?? '');
    _enabled = ag?.enabled ?? true;

    if (ag?.modelConfig.isNotEmpty == true) {
      try {
        final cfg = jsonDecode(ag!.modelConfig) as Map<String, dynamic>;
        _selectedChannelId = (cfg['channel_id'] as int?) ?? 0;
        _selectedModelId = (cfg['model_id'] as int?) ?? 0;
        _thinkingEnabled = (cfg['thinking_enabled'] as bool?) ?? false;
        _thinkingEffort = (cfg['thinking_effort'] as String?) ?? '';
        _contextMax = (cfg['context_max'] as int?) ?? 1048576;
        _outputMax = (cfg['output_max'] as int?) ?? 131072;
      } catch (_) {}
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadChannels();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _roleCtrl.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadChannels() async {
    final channels = await ref.read(channelRepositoryProvider).list();
    _enabledChannels = channels.where((c) => c.enabled).toList();
    if (_selectedChannelId > 0) {
      _channelModels = await ref
          .read(modelRepositoryProvider)
          .listByChannel(_selectedChannelId);
    }
    setState(() {});
  }

  Future<void> _onChannelChanged(int channelId) async {
    _selectedChannelId = channelId;
    _selectedModelId = 0;
    _channelModels = channelId > 0
        ? await ref.read(modelRepositoryProvider).listByChannel(channelId)
        : [];
    setState(() {});
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showSnack('请输入 Agent 名称');
      return;
    }

    try {
      final repo = ref.read(agentRepositoryProvider);
      final now = DateTime.now();
      final modelConfig = jsonEncode({
        'channel_id': _selectedChannelId,
        'model_id': _selectedModelId,
        'thinking_enabled': _thinkingEnabled,
        'thinking_effort': _thinkingEffort,
        'context_max': _contextMax,
        'output_max': _outputMax,
      });
      final data = AgentsCompanion(
        name: Value(name),
        description: Value(_descCtrl.text.trim()),
        role: Value(_roleCtrl.text.trim()),
        systemPrompt: Value(_promptCtrl.text.trim()),
        modelConfig: Value(modelConfig),
        enabled: Value(_enabled),
        updatedAt: Value(now),
      );
      if (_isEdit) {
        await repo.updateAgent(widget.agent!.id, data);
      } else {
        await repo.create(data.copyWith(createdAt: Value(now)));
      }
      ref.invalidate(agentListProvider);
      if (mounted) {
        _showSnack('Agent 已保存');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showSnack('保存失败: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _isEdit;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? '编辑 Agent' : '新建 Agent'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection('基本信息', [
              _buildTextField(_nameCtrl, '名称', 'Agent 名称'),
              const SizedBox(height: 14),
              _buildTextField(_descCtrl, '描述', '简要描述', maxLines: 2),
              const SizedBox(height: 14),
              _buildTextField(_roleCtrl, '角色', '如: 个人AI助手'),
              const SizedBox(height: 14),
              _buildTextField(_promptCtrl, 'System Prompt', null, maxLines: 3),
            ]),
            const SizedBox(height: 24),
            _buildSection('模型配置', [
              _buildChannelDropdown(),
              const SizedBox(height: 14),
              _buildModelDropdown(),
            ]),
            const SizedBox(height: 24),
            _buildSection('思考模式', [
              SwitchListTile(
                title: const Text('启用思考模式'),
                subtitle: const Text('启用后模型将进行深度推理'),
                value: _thinkingEnabled,
                onChanged: (v) => setState(() {
                  _thinkingEnabled = v;
                  if (!v) _thinkingEffort = '';
                }),
                contentPadding: EdgeInsets.zero,
              ),
              if (_thinkingEnabled) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue:
                      _thinkingEffort.isNotEmpty ? _thinkingEffort : null,
                  decoration: const InputDecoration(
                    labelText: '思考强度',
                    hintText: '选择推理强度',
                  ),
                  hint: const Text('选择强度',
                      style: TextStyle(color: AppTheme.textTertiary)),
                  items: const [
                    DropdownMenuItem(
                        value: 'low',
                        child: Text('低 (low)',
                            style: TextStyle(color: AppTheme.textPrimary))),
                    DropdownMenuItem(
                        value: 'medium',
                        child: Text('中 (medium)',
                            style: TextStyle(color: AppTheme.textPrimary))),
                    DropdownMenuItem(
                        value: 'high',
                        child: Text('高 (high)',
                            style: TextStyle(color: AppTheme.textPrimary))),
                    DropdownMenuItem(
                        value: 'max',
                        child: Text('最大 (max)',
                            style: TextStyle(color: AppTheme.textPrimary))),
                  ],
                  onChanged: (v) =>
                      setState(() => _thinkingEffort = v ?? ''),
                ),
              ],
            ]),
            const SizedBox(height: 24),
            _buildSection('高级设置', [
              _buildTokenDropdown(
                label: '最大上下文',
                hint: '上下文窗口大小',
                value: _contextMax,
                items: _kContextOptions,
                onChanged: (v) => setState(() => _contextMax = v),
              ),
              const SizedBox(height: 14),
              _buildTokenDropdown(
                label: '最大输出',
                hint: '单次回复 token 上限',
                value: _outputMax,
                items: _kOutputOptions,
                onChanged: (v) => setState(() => _outputMax = v),
              ),
            ]),
            const SizedBox(height: 24),
            _buildSection('状态', [
              SwitchListTile(
                title: const Text('启用 Agent'),
                subtitle: Text(_enabled ? '当前已启用' : '当前已禁用'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
                contentPadding: EdgeInsets.zero,
              ),
            ]),
            const SizedBox(height: 32),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEdit ? '保存修改' : '创建 Agent',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textTertiary,
                  letterSpacing: 0.3)),
        ),
        ...children,
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String? hint, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 13, color: AppTheme.textTertiary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _buildChannelDropdown() {
    return DropdownButtonFormField<int>(
      initialValue: _selectedChannelId > 0 &&
              _enabledChannels.any((c) => c.id == _selectedChannelId)
          ? _selectedChannelId
          : null,
      decoration: InputDecoration(
        labelText: '默认渠道',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
      hint: const Text('选择模型渠道',
          style: TextStyle(color: AppTheme.textTertiary)),
      items: [
        for (final ch in _enabledChannels)
          DropdownMenuItem(
            value: ch.id,
            child: Text(ch.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textPrimary)),
          ),
      ],
      onChanged: (v) => _onChannelChanged(v ?? 0),
    );
  }

  Widget _buildModelDropdown() {
    return DropdownButtonFormField<int>(
      key: ValueKey('model_$_selectedChannelId'),
      initialValue: _selectedModelId > 0 &&
              _channelModels.any((m) => m.id == _selectedModelId)
          ? _selectedModelId
          : null,
      decoration: InputDecoration(
        labelText: '默认模型',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
      hint: Text(_selectedChannelId > 0 ? '选择模型' : '请先选择渠道',
          style: const TextStyle(color: AppTheme.textTertiary)),
      items: [
        for (final m in _channelModels)
          DropdownMenuItem(
            value: m.id,
            child: Text(m.displayName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textPrimary)),
          ),
      ],
      onChanged: (v) => setState(() => _selectedModelId = v ?? 0),
    );
  }

  static const _kContextOptions = [
    4096, 8192, 16384, 32768, 65536, 131072, 262144, 524288, 1048576
  ];
  static const _kOutputOptions = [
    1024, 2048, 4096, 8192, 16384, 32768, 65536, 131072
  ];

  String _formatTokens(int tokens) {
    if (tokens >= 1048576) return '${(tokens / 1048576).toStringAsFixed(1)}M';
    if (tokens >= 1024) return '${tokens ~/ 1024}K';
    return tokens.toString();
  }

  Widget _buildTokenDropdown({
    required String label,
    required String hint,
    required int value,
    required List<int> items,
    required ValueChanged<int> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      initialValue: items.contains(value) ? value : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: '$hint（当前: ${_formatTokens(value)} tokens）',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
      hint: Text(hint, style: const TextStyle(color: AppTheme.textTertiary)),
      items: [
        for (final t in items)
          DropdownMenuItem(
            value: t,
            child: Text(_formatTokens(t),
                style: const TextStyle(color: AppTheme.textPrimary)),
          ),
      ],
      onChanged: (v) => onChanged(v ?? items.first),
    );
  }
}
