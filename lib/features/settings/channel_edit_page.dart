import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_theme.dart';
import '../../models/channel.dart';
import '../../services/local_providers.dart';
import 'channel_config_page.dart';

/// 渠道编辑独立页面 — 替代原来的 AlertDialog
class ChannelEditPage extends ConsumerStatefulWidget {
  final ModelChannel? channel;
  const ChannelEditPage({super.key, this.channel});

  @override
  ConsumerState<ChannelEditPage> createState() => _ChannelEditPageState();
}

class _ChannelEditPageState extends ConsumerState<ChannelEditPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _baseUrlCtrl;
  late final TextEditingController _apiKeyCtrl;
  late final TextEditingController _priorityCtrl;
  late final TextEditingController _timeoutCtrl;
  late final TextEditingController _retriesCtrl;
  late final TextEditingController _headersCtrl;

  String _type = 'openai_chat';
  bool _enabled = true;
  bool _headersLocked = true;

  bool get _isEdit => widget.channel != null;

  // JSON 模板
  static const _headersTemplate = '{\n  "X-Custom-Header": "value"\n}';

  @override
  void initState() {
    super.initState();
    final ch = widget.channel;
    _nameCtrl = TextEditingController(text: ch?.name ?? '');
    _baseUrlCtrl = TextEditingController(text: ch?.baseUrl ?? '');
    _apiKeyCtrl = TextEditingController();
    _priorityCtrl = TextEditingController(text: '${ch?.priority ?? 0}');
    _timeoutCtrl = TextEditingController(text: '${ch?.timeoutSeconds ?? 60}');
    _retriesCtrl = TextEditingController(text: '${ch?.maxRetries ?? 2}');

    final existingHeaders = ch?.headers ?? '';
    if (existingHeaders.trim().isEmpty) {
      _headersCtrl = TextEditingController(text: _headersTemplate);
      _headersLocked = true; // 模板未修改，禁用中
    } else {
      _headersCtrl = TextEditingController(text: existingHeaders);
      _headersLocked = false; // 已有自定义内容，启用
    }

    _type = ch?.type ?? 'openai_chat';
    _enabled = ch?.enabled ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _baseUrlCtrl.dispose();
    _apiKeyCtrl.dispose();
    _priorityCtrl.dispose();
    _timeoutCtrl.dispose();
    _retriesCtrl.dispose();
    _headersCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showSnack('请输入渠道名称');
      return;
    }

    final newChannel = ModelChannel(
      id: widget.channel?.id ?? 0,
      name: name,
      type: _type,
      baseUrl: _baseUrlCtrl.text.trim(),
      apiKeyRef: widget.channel?.apiKeyRef ?? '',
      apiKey: _apiKeyCtrl.text.trim(),
      enabled: _enabled,
      priority: int.tryParse(_priorityCtrl.text.trim()) ?? 0,
      timeoutSeconds: int.tryParse(_timeoutCtrl.text.trim()) ?? 60,
      maxRetries: int.tryParse(_retriesCtrl.text.trim()) ?? 2,
      headers: _headersLocked ? '' : _headersCtrl.text.trim(),
      extraBody: widget.channel?.extraBody ?? '',
      disabledParams: widget.channel?.disabledParams ?? '',
    );

    try {
      await ref.read(channelServiceProvider).save(newChannel);
      ref.invalidate(channelListProvider);
      if (mounted) {
        _showSnack('渠道已保存');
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
        title: Text(isEdit ? '编辑渠道' : '新建渠道'),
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
              _buildTextField(
                controller: _nameCtrl,
                label: '名称',
                hint: '例如：我的 OpenAI',
              ),
              const SizedBox(height: 14),
              _buildDropdown(),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _baseUrlCtrl,
                label: 'Base URL',
                hint: 'https://api.example.com',
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _apiKeyCtrl,
                label: 'API Key',
                hint: isEdit ? '留空表示不修改' : '请输入 API Key',
                obscure: true,
              ),
            ]),

            const SizedBox(height: 24),
            _buildSection('连接参数', [
              _buildTextField(
                controller: _priorityCtrl,
                label: '优先级',
                hint: '数字越大越优先，默认 0',
                number: true,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _timeoutCtrl,
                label: '超时秒数',
                hint: '默认 60',
                number: true,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _retriesCtrl,
                label: '重试次数',
                hint: '默认 2',
                number: true,
              ),
            ]),

            const SizedBox(height: 24),
            _buildSection('自定义配置', [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '自定义 Headers JSON',
                      style: TextStyle(
                        fontSize: 14,
                        color: _headersLocked
                            ? AppTheme.textTertiary
                            : AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Switch(
                    value: !_headersLocked,
                    onChanged: (v) => setState(() => _headersLocked = !v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _headersCtrl,
                maxLines: 4,
                enabled: !_headersLocked,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: _headersLocked
                      ? AppTheme.textTertiary
                      : AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: _headersLocked ? '模板未启用（点击右侧开关启用）' : '',
                  hintStyle: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _headersLocked
                          ? AppTheme.borderLight
                          : AppTheme.primaryColor.withValues(alpha: 0.4),
                    ),
                  ),
                  filled: true,
                  fillColor:
                      _headersLocked ? AppTheme.bgPrimary : AppTheme.bgCard,
                ),
              ),
            ]),

            const SizedBox(height: 24),
            _buildSection('状态', [
              SwitchListTile(
                title: const Text('启用渠道'),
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
                  isEdit ? '保存修改' : '创建渠道',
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
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textTertiary,
              letterSpacing: 0.3,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool obscure = false,
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _type,
      decoration: InputDecoration(
        labelText: '协议类型',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
      style: const TextStyle(fontSize: 15),
      items: const [
        DropdownMenuItem(
            value: 'anthropic',
            child: Text('Anthropic Messages', style: TextStyle(color: AppTheme.textPrimary))),
        DropdownMenuItem(
            value: 'openai_chat',
            child: Text('OpenAI Chat Completions', style: TextStyle(color: AppTheme.textPrimary))),
        DropdownMenuItem(
            value: 'openai_responses',
            child: Text('OpenAI Responses', style: TextStyle(color: AppTheme.textPrimary))),
        DropdownMenuItem(
            value: 'openai_compatible',
            child: Text('OpenAI Compatible', style: TextStyle(color: AppTheme.textPrimary))),
      ],
      onChanged: (v) => setState(() => _type = v ?? _type),
    );
  }
}
