import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';

import '../../common/theme/app_theme.dart';
import '../../common/widgets/confirm_dialog.dart';
import '../../database/app_database.dart';
import '../../models/chat.dart';
import '../../services/local/log_service.dart';
import '../../services/local_providers.dart';
import '../../services/shizuku/shizuku_bridge.dart';

final defaultAgentProvider = FutureProvider<AgentRow?>((ref) async {
  return ref.read(agentRepositoryProvider).getDefault();
});

final currentSessionIdProvider = StateProvider<int?>((ref) => null);
final chatMessagesProvider = StateProvider<List<ChatMessage>>((ref) => []);
final isLoadingProvider = StateProvider<bool>((ref) => false);
final chatShizukuBridgeProvider =
    Provider<ShizukuBridge>((ref) => ShizukuBridge());

final sessionListProvider =
    FutureProvider.family<List<SessionRow>, int>((ref, agentId) async {
  return ref.read(sessionRepositoryProvider).listByAgent(agentId);
});

/// 时间线条目 — 按实际发生顺序记录 AI 回复的每一段内容或工具事件
class TimelineEntry {
  final String type; // 'text' | 'tool'
  final String content;

  const TimelineEntry({required this.type, required this.content});

  factory TimelineEntry.fromJson(Map<String, dynamic> json) => TimelineEntry(
        type: json['type'] as String? ?? '',
        content: json['content'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'type': type, 'content': content};
}

class ChatMessage {
  final String role;
  final String content;
  final String thinking;
  final List<ToolCall>? toolCalls;
  final List<TimelineEntry> timeline;
  final List<MemoryCandidate>? memoryCandidates;
  final List<SkillCandidate>? skillCandidates;
  final DateTime time;

  const ChatMessage({
    required this.role,
    required this.content,
    this.thinking = '',
    this.toolCalls,
    this.timeline = const [],
    this.memoryCandidates,
    this.skillCandidates,
    required this.time,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    List<TimelineEntry> timeline;
    if (json['timeline'] is List) {
      timeline = (json['timeline'] as List)
          .map((e) => TimelineEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      // 向后兼容旧格式：从 contentSegments + toolEvents 重建时间线
      timeline = [];
      final segments = List<String>.from(json['contentSegments'] as List? ?? []);
      final events = List<String>.from(json['toolEvents'] as List? ?? []);
      var si = 0;
      var ei = 0;
      while (si < segments.length || ei < events.length) {
        if (si < segments.length) {
          final seg = segments[si++];
          if (seg.trim().isNotEmpty) {
            timeline.add(TimelineEntry(type: 'text', content: seg));
          }
        }
        if (ei < events.length) {
          timeline.add(TimelineEntry(type: 'tool', content: events[ei++]));
        }
      }
    }
    return ChatMessage(
      role: json['role'] as String? ?? '',
      content: json['content'] as String? ?? '',
      thinking: json['thinking'] as String? ?? '',
      toolCalls: (json['toolCalls'] as List<dynamic>?)
          ?.map((e) => ToolCall.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeline: timeline,
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'thinking': thinking,
        'toolCalls': toolCalls?.map((tc) => tc.toJson()).toList(),
        'timeline': timeline.map((e) => e.toJson()).toList(),
        'time': time.toIso8601String(),
      };
}

class ChatPage extends ConsumerStatefulWidget {
  final int? agentId;

  const ChatPage({super.key, this.agentId});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  String _sessionId = '';
  bool _cancelRequested = false;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    ref.read(logServiceProvider).info('system', '应用启动，新日志会话开始');
    _initSession();
  }

  Future<void> _initSession() async {
    final agent = await ref.read(defaultAgentProvider.future);
    if (agent == null || !mounted) return;
    // 尝试加载最近会话
    final latest =
        await ref.read(sessionRepositoryProvider).getLatest(agent.id);
    if (latest != null && mounted) {
      ref.read(currentSessionIdProvider.notifier).state = latest.id;
      _loadSessionMessages(latest.id);
    }
  }

  Future<void> _loadSessionMessages(int sessionId) async {
    final session = await ref.read(sessionRepositoryProvider).get(sessionId);
    if (session == null || !mounted) return;
    try {
      final list = jsonDecode(session.messagesJson) as List<dynamic>;
      final messages = list
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      ref.read(chatMessagesProvider.notifier).state = messages;
    } catch (_) {
      ref.read(chatMessagesProvider.notifier).state = [];
    }
  }

  Future<void> _saveCurrentSession() async {
    final sessionId = ref.read(currentSessionIdProvider);
    if (sessionId == null) return;
    final messages = ref.read(chatMessagesProvider);
    final json = jsonEncode(messages.map((m) => m.toJson()).toList());
    await ref.read(sessionRepositoryProvider).updateMessages(sessionId, json);
  }

  void _newSession() {
    ref.read(chatMessagesProvider.notifier).state = [];
    ref.read(currentSessionIdProvider.notifier).state = null;
    setState(() => _sessionId = DateTime.now().millisecondsSinceEpoch.toString());
  }

  /// 自动为会话命名（取第一条用户消息的前20个字符）
  Future<void> _autoTitleSession(int sessionId, String firstMessage) async {
    final title = firstMessage.length > 20
        ? '${firstMessage.substring(0, 20)}...'
        : firstMessage;
    await ref.read(sessionRepositoryProvider).updateTitle(sessionId, title);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// 将文本填入输入框并聚焦（点击用户消息气泡时调用）
  void fillInput(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: text.length),
    );
    _focusNode.requestFocus();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _cancelRequested = false;
    _controller.clear();
    final messages = ref.read(chatMessagesProvider);
    final time = DateTime.now();
    final isFirstMessage = messages.isEmpty;

    setState(() {
      ref.read(chatMessagesProvider.notifier).state = [
        ...messages,
        ChatMessage(role: 'user', content: text, time: time),
        ChatMessage(role: 'assistant', content: '', time: time),
      ];
    });

    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final runtime = ref.read(chatRuntimeProvider);
      final history = messages
          .map((m) => <String, dynamic>{'role': m.role, 'content': m.content})
          .toList();

      // 使用默认启用的 Agent
      final defaultAgent =
          await ref.read(agentRepositoryProvider).getDefault();
      if (defaultAgent == null) throw Exception('默认 Agent 不存在');
      final resolvedId = defaultAgent.id;

      // 新会话：自动创建 DB 会话记录
      var sessionId = ref.read(currentSessionIdProvider);
      if (sessionId == null) {
        sessionId = await ref.read(sessionRepositoryProvider).create(
              SessionsCompanion(
                agentId: Value(resolvedId),
                title: const Value('新对话'),
                createdAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
              ),
            );
        ref.read(currentSessionIdProvider.notifier).state = sessionId;
        ref.invalidate(sessionListProvider(resolvedId));
      }
      // 首条消息自动命名
      if (isFirstMessage || messages.isEmpty) {
        await _autoTitleSession(sessionId, text);
      }

      final stream = runtime.sendStream(
        resolvedId,
        text,
        sessionId: _sessionId,
        history: history,
        confirmToolCall: _confirmToolCall,
        handleToolResult: _handleToolBridge,
      );

      var content = '';
      var thinking = '';
      var lastContentEnd = 0;
      var lastThinkingEnd = 0;
      final toolCalls = <ToolCall>[];
      final timeline = <TimelineEntry>[];
      await for (final chunk in stream) {
        content += (chunk['content'] as String?) ?? '';
        thinking += (chunk['thinking'] as String?) ?? '';
        final event = (chunk['event'] as String?) ?? '';
        if (event == 'tool_call') {
          if (thinking.length > lastThinkingEnd) {
            timeline.add(TimelineEntry(type: 'thinking', content: thinking.substring(lastThinkingEnd)));
            lastThinkingEnd = thinking.length;
          }
          if (content.length > lastContentEnd) {
            timeline.add(TimelineEntry(type: 'text', content: content.substring(lastContentEnd)));
            lastContentEnd = content.length;
          }
          final tc = chunk['tool_call'];
          if (tc is Map<String, dynamic>) {
            toolCalls.add(ToolCall.fromJson(tc));
          }
          final toolName = (chunk['tool_name'] as String?) ?? '工具';
          timeline.add(TimelineEntry(type: 'tool', content: '正在执行: $toolName'));
        } else if (event == 'tool_confirm') {
          timeline.add(TimelineEntry(type: 'tool', content: '等待确认...'));
        } else if (event == 'tool_result') {
          final result = chunk['tool_result'];
          final toolName = (chunk['tool_name'] as String?) ?? '工具';
          if (result is Map<String, dynamic>) {
            timeline.add(TimelineEntry(type: 'tool', content: '$toolName - ${_formatToolResult(result)}'));
          }
        }
        final done = chunk['done'] == true;

        if (_cancelRequested) {
          timeline.add(const TimelineEntry(type: 'tool', content: '已停止'));
          final list = ref.read(chatMessagesProvider);
          final updated = List<ChatMessage>.from(list);
          if (updated.isNotEmpty && updated.last.role == 'assistant') {
            updated[updated.length - 1] = ChatMessage(
              role: 'assistant',
              content: content,
              thinking: thinking,
              toolCalls: List<ToolCall>.from(toolCalls),
              timeline: List<TimelineEntry>.from(timeline),
              time: updated.last.time,
            );
          }
          ref.read(chatMessagesProvider.notifier).state = updated;
          ref.read(isLoadingProvider.notifier).state = false;
          await _saveCurrentSession();
          return;
        }

        final list = ref.read(chatMessagesProvider);
        final updated = List<ChatMessage>.from(list);
        if (updated.isNotEmpty && updated.last.role == 'assistant') {
          updated[updated.length - 1] = ChatMessage(
            role: 'assistant',
            content: content,
            thinking: thinking,
            toolCalls: List<ToolCall>.from(toolCalls),
            timeline: List<TimelineEntry>.from(timeline),
            time: updated.last.time,
          );
        }
        ref.read(chatMessagesProvider.notifier).state = updated;

        if (done) break;
      }
      final flushThinking = thinking.length > lastThinkingEnd;
      final flushContent = content.length > lastContentEnd;
      if (flushThinking) {
        timeline.add(TimelineEntry(type: 'thinking', content: thinking.substring(lastThinkingEnd)));
      }
      if (flushContent) {
        timeline.add(TimelineEntry(type: 'text', content: content.substring(lastContentEnd)));
      }
      if (flushThinking || flushContent) {
        final list = ref.read(chatMessagesProvider);
        final updated = List<ChatMessage>.from(list);
        if (updated.isNotEmpty && updated.last.role == 'assistant') {
          updated[updated.length - 1] = ChatMessage(
            role: 'assistant',
            content: updated.last.content,
            thinking: updated.last.thinking,
            toolCalls: updated.last.toolCalls,
            timeline: List<TimelineEntry>.from(timeline),
            time: updated.last.time,
          );
        }
        ref.read(chatMessagesProvider.notifier).state = updated;
      }
    } catch (e) {
      final list = ref.read(chatMessagesProvider);
      final updated = List<ChatMessage>.from(list);
      if (updated.isNotEmpty && updated.last.role == 'assistant') {
        updated[updated.length - 1] = ChatMessage(
          role: 'assistant',
          content: updated.last.content.isNotEmpty
              ? updated.last.content
              : '错误: ${e.toString()}',
          time: updated.last.time,
        );
      }
      ref.read(chatMessagesProvider.notifier).state = updated;
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
      await _saveCurrentSession();
    }

    _scrollToBottom();
  }

  Future<bool> _confirmToolCall(Map<String, dynamic> confirmation) async {
    final result = confirmation['tool_result'];
    final risk = result is Map<String, dynamic>
        ? (result['risk_level'] as String?) ?? 'medium'
        : 'medium';
    if (!mounted) return false;
    return await ConfirmDialog.show(
          context,
          title: '确认执行 Skill',
          message: '该操作需要确认后继续执行。\n风险等级: $risk',
          isDangerous: risk == 'high' || risk == 'critical',
        ) ??
        false;
  }

  Future<String?> _handleToolBridge(Map<String, dynamic> result) async {
    final capability = (result['capability'] as String?) ?? '';
    final logId = (result['execution_log_id'] as num?)?.toInt() ?? 0;
    if (capability.isEmpty) return null;

    final bridge = ref.read(chatShizukuBridgeProvider);
    final params = result['params'] is Map<String, dynamic>
        ? result['params'] as Map<String, dynamic>
        : <String, dynamic>{};
    try {
      final output = await _executeBridge(bridge, capability, params);
      final text = output?.toString() ?? '工具执行失败或返回空结果';
      if (logId > 0) {
        await ref.read(skillServiceProvider).updateExecutionLog(
              logId,
              success: output != null,
              output: output == null ? '' : text,
              error: output == null ? '执行失败或返回空结果' : '',
            );
      }
      return text;
    } catch (e) {
      if (logId > 0) {
        await ref.read(skillServiceProvider).updateExecutionLog(
              logId,
              success: false,
              output: '',
              error: e.toString(),
            );
      }
      return '工具执行失败: $e';
    }
  }

  String _formatToolResult(Map<String, dynamic> result) {
    if (result['cancelled'] == true) return '已取消';
    if (result['need_confirm'] == true) return '等待确认...';
    if (result['success'] == true) return '完成';
    final error = (result['error'] as String?) ?? '';
    return error.isNotEmpty ? '失败' : '完成';
  }


  Future<Object?> _executeBridge(
    ShizukuBridge bridge,
    String capability,
    Map<String, dynamic> params,
  ) async {
    switch (capability) {
      case 'package.list':
        final includeSystem = params['includeSystemApps'] as bool? ?? false;
        final packages =
            await bridge.listPackages(includeSystem: includeSystem);
        return packages.isNotEmpty ? packages.join('\n') : '未获取到应用列表';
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
        final x = (params['x'] as num?)?.toInt() ?? 0;
        final y = (params['y'] as num?)?.toInt() ?? 0;
        if (x == 0 && y == 0) throw ArgumentError('x, y are required');
        final ok = await bridge.inputTap(x, y);
        return ok ? '已在 ($x, $y) 执行点击' : null;
      case 'input.swipe':
        final x1 = (params['x1'] as num?)?.toInt() ?? 0;
        final y1 = (params['y1'] as num?)?.toInt() ?? 0;
        final x2 = (params['x2'] as num?)?.toInt() ?? 0;
        final y2 = (params['y2'] as num?)?.toInt() ?? 0;
        final dur = (params['durationMs'] as num?)?.toInt() ?? 300;
        if (x1 == 0 && y1 == 0) throw ArgumentError('起点坐标不能为空');
        final ok = await bridge.inputSwipe(x1, y1, x2, y2, dur);
        return ok ? '已从 ($x1, $y1) 滑动到 ($x2, $y2)' : null;
      case 'input.text':
        final text = params['text'] as String? ?? '';
        if (text.isEmpty) throw ArgumentError('text is required');
        final ok = await bridge.inputText(text);
        return ok ? '已输入文本: $text' : null;
      case 'input.keyevent':
        final keyCode = (params['keyCode'] as num?)?.toInt() ?? 0;
        if (keyCode == 0) throw ArgumentError('keyCode is required');
        final ok = await bridge.inputKeyEvent(keyCode);
        return ok ? '已发送按键: keyCode=$keyCode' : null;
      default:
        throw UnsupportedError('聊天页暂不支持该能力: $capability');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final agentAsync = ref.watch(defaultAgentProvider);
    final messages = ref.watch(chatMessagesProvider);

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.bgPrimary,
      resizeToAvoidBottomInset: false,
      drawer: _buildSidebar(),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(agentAsync),
                Expanded(
                  child: messages.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.fromLTRB(
                              16, 8, 16, 100 + bottomInset),
                          itemCount: messages.length,
                          cacheExtent: 500,
                          itemBuilder: (ctx, i) => RepaintBoundary(
                            child: _MessageBubble(
                              key: ValueKey(
                                  '${messages[i].time.millisecondsSinceEpoch}_$i'),
                              message: messages[i],
                            ),
                          ),
                        ),
                ),
              ],
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              bottom: 12 + bottomInset,
              left: MediaQuery.of(context).size.width * 0.05,
              right: MediaQuery.of(context).size.width * 0.05,
              child: _buildFloatingInput(),
            ),
          ],
        ),
      ),
    );
  }

  double _panStartX = 0;
  double _panDx = 0;

  void _onPanStart(DragStartDetails d) {
    _panStartX = d.localPosition.dx;
    _panDx = 0;
  }

  void _onPanUpdate(DragUpdateDetails d) {
    _panDx = d.localPosition.dx - _panStartX;
  }

  void _onPanEnd(DragEndDetails _) {
    if (_panDx > 60) {
      _scaffoldKey.currentState?.openDrawer();
    }
    _panDx = 0;
  }

  Widget _buildTopBar(AsyncValue<AgentRow?> agentAsync) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: const BoxDecoration(
          color: AppTheme.bgPrimary,
          border: Border(
            bottom: BorderSide(color: AppTheme.borderLight, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, size: 22),
              color: AppTheme.textSecondary,
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              tooltip: '侧边栏',
            ),
            Expanded(
              child: agentAsync.when(
                data: (agent) => Text(
                  agent?.name ?? '对话',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                loading: () => const Text(
                  '加载中...',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                error: (_, __) => const Text(
                  '对话',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_comment_outlined, size: 20),
              color: AppTheme.textSecondary,
              tooltip: '新对话',
              onPressed: _newSession,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.borderLight, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 22,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '紫荆花',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'AI Agent',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    '对话历史',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textTertiary,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    color: AppTheme.textTertiary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: '新对话',
                    onPressed: () {
                      _scaffoldKey.currentState?.closeDrawer();
                      _newSession();
                    },
                  ),
                ],
              ),
            ),
            Expanded(child: _buildSessionList()),
            const Divider(height: 0.5),
            _buildSidebarFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionList() {
    final agentAsync = ref.watch(defaultAgentProvider);
    return agentAsync.when(
      data: (agent) {
        if (agent == null) {
          return const Center(
            child: Text('请先在设置中启用 Agent',
                style: TextStyle(color: AppTheme.textTertiary, fontSize: 13)),
          );
        }
        final sessionsAsync = ref.watch(sessionListProvider(agent.id));
        return sessionsAsync.when(
          data: (sessions) {
            if (sessions.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          size: 32,
                          color: AppTheme.textTertiary.withAlpha(100)),
                      const SizedBox(height: 8),
                      const Text('暂无对话记录',
                          style: TextStyle(
                              fontSize: 13, color: AppTheme.textTertiary)),
                    ],
                  ),
                ),
              );
            }
            final currentId = ref.watch(currentSessionIdProvider);
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: sessions.length,
              cacheExtent: 300,
              itemBuilder: (ctx, i) =>
                  _buildSessionTile(sessions[i], isActive: sessions[i].id == currentId),
            );
          },
          loading: () => const Center(
            child:
                SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => const Center(
            child: Text('加载失败',
                style: TextStyle(color: AppTheme.textTertiary, fontSize: 13)),
          ),
        );
      },
      loading: () => const Center(
        child:
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, __) => const Center(
        child: Text('加载失败',
            style: TextStyle(color: AppTheme.textTertiary, fontSize: 13)),
      ),
    );
  }

  Widget _buildSessionTile(SessionRow session, {bool isActive = false}) {
    final dateStr =
        '${session.updatedAt.month}/${session.updatedAt.day} ${session.updatedAt.hour}:${session.updatedAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: isActive ? AppTheme.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            _scaffoldKey.currentState?.closeDrawer();
            // 加载选中会话的消息
            ref.read(currentSessionIdProvider.notifier).state = session.id;
            _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
            await _loadSessionMessages(session.id);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppTheme.primaryColor.withAlpha(25)
                        : AppTheme.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isActive ? Icons.chat_bubble : Icons.chat_bubble_outline,
                    size: 18,
                    color: isActive
                        ? AppTheme.primaryColor
                        : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w500,
                          color: isActive
                              ? AppTheme.primaryColor
                              : AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  color: AppTheme.textTertiary.withAlpha(120),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () async {
                    final confirmed = await ConfirmDialog.show(
                      context,
                      title: '删除会话',
                      message: '确定要删除"${session.title}"吗？',
                      isDangerous: true,
                    );
                    if (confirmed == true) {
                      await ref
                          .read(sessionRepositoryProvider)
                          .delete(session.id);
                      if (ref.read(currentSessionIdProvider) == session.id) {
                        ref.read(chatMessagesProvider.notifier).state = [];
                        ref.read(currentSessionIdProvider.notifier).state = null;
                      }
                      ref.invalidate(sessionListProvider(session.agentId));
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFooter() {
    return Column(
      children: [
        InkWell(
          onTap: () {
            _scaffoldKey.currentState?.closeDrawer();
            context.push('/agents');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.smart_toy, size: 20, color: AppTheme.textSecondary),
                ),
                const SizedBox(width: 12),
                const Text('Agent 管理',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 20, color: AppTheme.textTertiary),
              ],
            ),
          ),
        ),
        InkWell(
          onTap: () {
            _scaffoldKey.currentState?.closeDrawer();
            context.push('/settings');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.tune, size: 20, color: AppTheme.textSecondary),
                ),
                const SizedBox(width: 12),
                const Text('设置',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 20, color: AppTheme.textTertiary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '有什么可以帮助你的？',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '我是你的 AI 助手，可以回答问题、执行任务、管理记忆。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String> _getTempDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/ai_temp');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir.path;
  }

  Future<void> _pickAndUpload({required bool imageOnly}) async {
    try {
      final result = imageOnly
          ? await FilePicker.pickFiles(type: FileType.image)
          : await FilePicker.pickFiles();
      if (result == null || result.files.isEmpty) return;
      final picked = result.files.first;
      if (picked.path == null) return;

      final src = File(picked.path!);
      final tempDir = await _getTempDir();
      var filename = picked.name;
      // 防止重名
      final destPath = '$tempDir/$filename';
      if (File(destPath).existsSync()) {
        final ext = filename.contains('.') ? filename.substring(filename.lastIndexOf('.')) : '';
        filename = '${filename.replaceAll(ext, '')}_${DateTime.now().millisecondsSinceEpoch}$ext';
      }
      await src.copy('$tempDir/$filename');

      // 插入系统消息告知 AI
      final time = DateTime.now();
      final typeLabel = imageOnly ? '图片' : '文件';
      final messages = ref.read(chatMessagesProvider);
      ref.read(chatMessagesProvider.notifier).state = [
        ...messages,
        ChatMessage(
          role: 'user',
          content: '[上传$typeLabel: $filename]',
          time: time,
        ),
        ChatMessage(role: 'assistant', content: '', time: time),
      ];

      // 自动触发 AI 响应（unawaited，流式更新异步完成）
      unawaited(_autoRespondToUpload(filename, typeLabel));
    } catch (e) {
      debugPrint('文件上传失败: $e');
    }
  }

  Future<void> _autoRespondToUpload(String filename, String typeLabel) async {
    _cancelRequested = false;
    ref.read(isLoadingProvider.notifier).state = true;
    try {
      final runtime = ref.read(chatRuntimeProvider);
      final defaultAgent = await ref.read(agentRepositoryProvider).getDefault();
      if (defaultAgent == null) throw Exception('默认 Agent 不存在');

      var sessionId = ref.read(currentSessionIdProvider);
      if (sessionId == null) {
        sessionId = await ref.read(sessionRepositoryProvider).create(
              SessionsCompanion(
                agentId: Value(defaultAgent.id),
                title: Value(filename),
                createdAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
              ),
            );
        ref.read(currentSessionIdProvider.notifier).state = sessionId;
      }

      final prompt = '我上传了一个$typeLabel: $filename。请帮我查看和处理这个文件。';
      final stream = runtime.sendStream(
        defaultAgent.id, prompt,
        sessionId: _sessionId,
        history: [],
        confirmToolCall: _confirmToolCall,
        handleToolResult: _handleToolBridge,
      );

      var content = '';
      var thinking = '';
      var lastContentEnd = 0;
      var lastThinkingEnd = 0;
      final toolCalls = <ToolCall>[];
      final timeline = <TimelineEntry>[];
      await for (final chunk in stream) {
        content += (chunk['content'] as String?) ?? '';
        thinking += (chunk['thinking'] as String?) ?? '';
        final event = (chunk['event'] as String?) ?? '';
        if (event == 'tool_call') {
          if (thinking.length > lastThinkingEnd) {
            timeline.add(TimelineEntry(type: 'thinking', content: thinking.substring(lastThinkingEnd)));
            lastThinkingEnd = thinking.length;
          }
          if (content.length > lastContentEnd) {
            timeline.add(TimelineEntry(type: 'text', content: content.substring(lastContentEnd)));
            lastContentEnd = content.length;
          }
          final tc = chunk['tool_call'];
          if (tc is Map<String, dynamic>) toolCalls.add(ToolCall.fromJson(tc));
          timeline.add(TimelineEntry(type: 'tool', content: '正在执行: ${chunk['tool_name'] ?? '工具'}'));
        } else if (event == 'tool_confirm') {
          timeline.add(TimelineEntry(type: 'tool', content: '等待确认...'));
        } else if (event == 'tool_result') {
          final result = chunk['tool_result'];
          final toolName = (chunk['tool_name'] as String?) ?? '工具';
          if (result is Map<String, dynamic>) timeline.add(TimelineEntry(type: 'tool', content: '$toolName - ${_formatToolResult(result)}'));
        }
        if (_cancelRequested) {
          timeline.add(const TimelineEntry(type: 'tool', content: '已停止'));
          final list2 = ref.read(chatMessagesProvider);
          final updated2 = List<ChatMessage>.from(list2);
          if (updated2.isNotEmpty && updated2.last.role == 'assistant') {
            updated2[updated2.length - 1] = ChatMessage(
              role: 'assistant', content: content, thinking: thinking,
              toolCalls: List<ToolCall>.from(toolCalls),
              timeline: List<TimelineEntry>.from(timeline),
              time: updated2.last.time,
            );
          }
          ref.read(chatMessagesProvider.notifier).state = updated2;
          ref.read(isLoadingProvider.notifier).state = false;
          await _saveCurrentSession();
          return;
        }
        if (chunk['done'] == true) break;
        final list = ref.read(chatMessagesProvider);
        final updated = List<ChatMessage>.from(list);
        if (updated.isNotEmpty && updated.last.role == 'assistant') {
          updated[updated.length - 1] = ChatMessage(
            role: 'assistant', content: content, thinking: thinking,
            toolCalls: List<ToolCall>.from(toolCalls),
            timeline: List<TimelineEntry>.from(timeline),
            time: updated.last.time,
          );
        }
        ref.read(chatMessagesProvider.notifier).state = updated;
      }
      final flushThinking = thinking.length > lastThinkingEnd;
      final flushContent = content.length > lastContentEnd;
      if (flushThinking) {
        timeline.add(TimelineEntry(type: 'thinking', content: thinking.substring(lastThinkingEnd)));
      }
      if (flushContent) {
        timeline.add(TimelineEntry(type: 'text', content: content.substring(lastContentEnd)));
      }
      if (flushThinking || flushContent) {
        final list = ref.read(chatMessagesProvider);
        final updated = List<ChatMessage>.from(list);
        if (updated.isNotEmpty && updated.last.role == 'assistant') {
          updated[updated.length - 1] = ChatMessage(
            role: 'assistant',
            content: updated.last.content,
            thinking: updated.last.thinking,
            toolCalls: updated.last.toolCalls,
            timeline: List<TimelineEntry>.from(timeline),
            time: updated.last.time,
          );
        }
        ref.read(chatMessagesProvider.notifier).state = updated;
      }
    } catch (e) {
      final list = ref.read(chatMessagesProvider);
      final updated = List<ChatMessage>.from(list);
      if (updated.isNotEmpty && updated.last.role == 'assistant') {
        updated[updated.length - 1] = ChatMessage(
          role: 'assistant',
          content: '处理文件时出错: $e',
          time: updated.last.time,
        );
      }
      ref.read(chatMessagesProvider.notifier).state = updated;
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
      await _saveCurrentSession();
    }
  }

  Widget _buildAttachButton() {
    return PopupMenuButton<String>(
      offset: const Offset(0, -125),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      color: AppTheme.bgPrimary,
      elevation: 4,
      onOpened: () => setState(() => _menuOpen = true),
      onCanceled: () => setState(() => _menuOpen = false),
      onSelected: (value) {
        setState(() => _menuOpen = false);
        switch (value) {
          case 'image':
            _pickAndUpload(imageOnly: true);
            break;
          case 'file':
            _pickAndUpload(imageOnly: false);
            break;
        }
      },
      itemBuilder: (ctx) => [
        const PopupMenuItem(
          value: 'image',
          child: Row(children: [
            Icon(Icons.image_outlined, size: 20, color: AppTheme.primaryColor),
            SizedBox(width: 10),
            Text('上传图片', style: TextStyle(fontSize: 14, color: AppTheme.textPrimary)),
          ]),
        ),
        const PopupMenuItem(
          value: 'file',
          child: Row(children: [
            Icon(Icons.attach_file, size: 20, color: AppTheme.primaryColor),
            SizedBox(width: 10),
            Text('上传文件', style: TextStyle(fontSize: 14, color: AppTheme.textPrimary)),
          ]),
        ),
      ],
      child: AnimatedRotation(
        turns: _menuOpen ? 0.125 : 0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38, height: 38,
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            color: _menuOpen ? AppTheme.primaryLight : AppTheme.bgSecondary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(Icons.add, size: 22,
              color: _menuOpen ? AppTheme.primaryColor : AppTheme.textSecondary),
        ),
      ),
    );
  }

  Widget _buildFloatingInput() {
    final loading = ref.watch(isLoadingProvider);
    final focused = _focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: focused
              ? AppTheme.primaryColor.withAlpha(80)
              : AppTheme.borderColor.withAlpha(180),
          width: 0.5,
        ),
        boxShadow: [
          if (focused)
            BoxShadow(
              color: AppTheme.primaryColor.withAlpha(30),
              blurRadius: 18,
              offset: const Offset(0, 0),
              spreadRadius: 0,
            ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(width: 4),
          _buildAttachButton(),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: !loading,
              maxLines: 4,
              minLines: 1,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
              decoration: const InputDecoration(
                hintText: '发送消息...',
                hintStyle:
                    TextStyle(color: AppTheme.textTertiary, fontSize: 15),
                filled: true,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                isDense: true,
              ),
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.only(bottom: 2, right: 2),
            decoration: BoxDecoration(
              color: loading ? AppTheme.errorColor : AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: IconButton(
              onPressed: loading ? () => _cancelRequested = true : _sendMessage,
              icon: loading
                  ? const Icon(Icons.stop_rounded, size: 20)
                  : const Icon(Icons.arrow_upward_rounded, size: 18),
              color: Colors.white,
              padding: EdgeInsets.zero,
              iconSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatefulWidget {
  final ChatMessage message;

  const _MessageBubble({super.key, required this.message});

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble> {
  bool _thinkingExpanded = false;

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final isUser = message.role == 'user';
    final hasThinking = !isUser && message.thinking.isNotEmpty;

    // 用户消息：气泡样式，点击可编辑重发
    if (isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12, left: 48),
        child: GestureDetector(
          onTap: () {
            final chatState = context.findAncestorStateOfType<_ChatPageState>();
            chatState?.fillInput(message.content);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.bgSecondary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: MarkdownBody(
              data: message.content.isEmpty ? '　' : message.content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 15, height: 1.6, letterSpacing: -0.1,
                ),
                code: const TextStyle(
                  color: AppTheme.textPrimary, backgroundColor: AppTheme.bgSecondary, fontSize: 13, fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
      );
    }

    // 助手消息：时间线样式 — 按实际发生顺序渲染
    final timeline = message.timeline;
    final hasTimelineThinking = timeline.any((e) => e.type == 'thinking');

    // 收集条目数据
    final entryData = <Map<String, dynamic>>[];
    // 向后兼容：旧消息没有 thinking 时间线条目，用 accumulated thinking 兜底
    if (hasThinking && !hasTimelineThinking) {
      entryData.add({'type': 'thinking', 'content': message.thinking});
    }
    for (final entry in timeline) {
      if (entry.type == 'thinking') {
        if (entry.content.trim().isNotEmpty) {
          entryData.add({'type': 'thinking', 'content': entry.content});
        }
      } else if (entry.type == 'text') {
        if (entry.content.trim().isNotEmpty) {
          entryData.add({'type': 'text', 'content': entry.content});
        }
      } else if (entry.type == 'tool') {
        entryData.add({'type': 'tool', 'event': entry.content});
      }
    }
    if (entryData.isEmpty && message.content.isNotEmpty) {
      entryData.add({'type': 'text', 'content': message.content});
    }

    // 压缩连续重复的工具调用（相同工具调用超过2次时折叠为首次调用 + 计数）
    final displayData = <Map<String, dynamic>>[];
    for (var idx = 0; idx < entryData.length; idx++) {
      final e = entryData[idx];
      if (e['type'] != 'tool' || !(e['event'] as String).startsWith('正在执行: ')) {
        displayData.add(e);
        continue;
      }
      final toolName = (e['event'] as String).substring(6).trim();
      var runCount = 1;
      var peek = idx + 1;
      while (peek < entryData.length) {
        final pk = entryData[peek];
        if (pk['type'] == 'tool' && (pk['event'] as String) == '正在执行: $toolName') {
          runCount++;
          peek++;
        } else if (pk['type'] == 'tool' && !(pk['event'] as String).startsWith('正在执行: ')) {
          peek++;
        } else {
          break;
        }
      }
      if (runCount > 2) {
        displayData.add(e);
        var r = idx + 1;
        while (r < peek && entryData[r]['type'] == 'tool' &&
            !(entryData[r]['event'] as String).startsWith('正在执行: ')) {
          displayData.add(entryData[r]);
          r++;
        }
        displayData.add({'type': 'tool', 'event': '（重复 $runCount 次）'});
        idx = peek - 1;
      } else {
        displayData.add(e);
      }
    }

    // 构建 Widget
    final entries = <Widget>[];
    for (var i = 0; i < displayData.length; i++) {
      final data = displayData[i];
      final isFirst = i == 0;
      final isLast = i == displayData.length - 1;
      switch (data['type'] as String) {
        case 'thinking':
          final thinkingText = data['content'] as String;
          entries.add(_TimelineEntry(
            icon: Icons.psychology_outlined,
            dotColor: const Color(0xFF7C4DFF),
            label: '思考',
            isFirst: isFirst, isLast: isLast,
            isExpanded: _thinkingExpanded,
            onToggle: () => setState(() => _thinkingExpanded = !_thinkingExpanded),
            expandedChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
              child: Text(thinkingText,
                  style: const TextStyle(color: Color(0xFF4A3B6B), fontSize: 13, height: 1.5)),
            ),
          ));
        case 'text':
          entries.add(_TimelineEntry(
            isFirst: isFirst, isLast: isLast, isExpanded: true,
            expandedChild: Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
              child: MarkdownBody(
                data: data['content'] as String, selectable: true,
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, height: 1.6, letterSpacing: -0.1),
                  code: const TextStyle(color: AppTheme.textPrimary, backgroundColor: AppTheme.bgSecondary, fontSize: 13, fontFamily: 'monospace'),
                  codeblockDecoration: BoxDecoration(color: AppTheme.bgSecondary, borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ));
        case 'tool':
          entries.add(_ToolEventEntry(event: data['event'] as String, isFirst: isFirst, isLast: isLast));
      }
    }

    // 记忆候选
    if (message.memoryCandidates != null && message.memoryCandidates!.isNotEmpty) {
      entries.add(Padding(
        padding: const EdgeInsets.only(left: 26, top: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.successColor.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.memory, size: 14, color: AppTheme.successColor),
              const SizedBox(width: 6),
              Text(
                '${message.memoryCandidates!.length} 条记忆候选',
                style: const TextStyle(color: AppTheme.successColor, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ));
    }

    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: entries,
      ),
    );
  }

}

/// 时间线中的一步 — 圆点 + 竖线 + 内容
class _TimelineEntry extends StatelessWidget {
  final IconData? icon;
  final Color? dotColor;
  final String? label;
  final bool isFirst;
  final bool isLast;
  final bool isExpanded;
  final VoidCallback? onToggle;
  final Widget? expandedChild;

  const _TimelineEntry({
    this.icon,
    this.dotColor,
    this.label,
    this.isFirst = false,
    this.isLast = false,
    this.isExpanded = false,
    this.onToggle,
    this.expandedChild,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 圆点 + 竖线 列
        SizedBox(
          width: 20,
          height: expandedChild != null && isExpanded
              ? null
              : 24,
          child: CustomPaint(
            painter: _DotLinePainter(
              dotColor: dotColor ?? AppTheme.textSecondary,
              hasLineTop: !isFirst,
              hasLineBottom: !isLast,
              hasDot: true,
              dotY: (expandedChild != null && isExpanded) ? 20.0 : null,
            ),
          ),
        ),
        const SizedBox(width: 6),
        // 内容
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (label != null && onToggle != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 14, color: dotColor ?? AppTheme.textSecondary),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: dotColor ?? AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        size: 14, color: dotColor ?? AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          if (expandedChild != null && isExpanded) expandedChild!,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: dotColor ?? AppTheme.textSecondary),
                  const SizedBox(width: 4),
                ],
                Text(label!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: dotColor ?? AppTheme.textSecondary)),
              ],
            ),
          ),
        if (expandedChild != null && isExpanded) expandedChild!,
      ],
    );
  }
}

/// 工具调用事件条目
class _ToolEventEntry extends StatelessWidget {
  final String event;
  final bool isFirst;
  final bool isLast;

  const _ToolEventEntry({
    required this.event,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = _parseEvent(event);
    return _TimelineEntry(
      icon: parsed.icon,
      dotColor: parsed.color,
      label: parsed.label,
      isFirst: isFirst,
      isLast: isLast,
    );
  }

  _ParsedEvent _parseEvent(String event) {
    // 等待确认
    if (event.contains('等待确认')) {
      return _ParsedEvent(Icons.hourglass_bottom, const Color(0xFFF59E0B), event);
    }
    // 已取消
    if (event.contains('已取消')) {
      return _ParsedEvent(Icons.cancel_outlined, AppTheme.errorColor, event);
    }
    // 失败
    if (event.contains('失败') || event.contains('错误')) {
      return _ParsedEvent(Icons.error_outline, AppTheme.errorColor, event);
    }
    // 完成
    if (event.contains('完成') || event.contains('成功')) {
      return _ParsedEvent(Icons.check_circle_outline, AppTheme.successColor, event);
    }
    // 执行中
    if (event.contains('正在执行') || event.contains('执行')) {
      return _ParsedEvent(Icons.settings, AppTheme.textSecondary, event);
    }
    // 默认
    return _ParsedEvent(Icons.circle, AppTheme.textSecondary, event);
  }
}

class _ParsedEvent {
  final IconData icon;
  final Color color;
  final String label;
  const _ParsedEvent(this.icon, this.color, this.label);
}

/// 绘制圆点和连接竖线
/// [dotY] 为 null 时自动居中 (size.height/2)，适用于高度固定的短条目
/// [dotY] 指定值时固定从顶部偏移，适用于高度不定的扩展条目（文本内容）
class _DotLinePainter extends CustomPainter {
  final Color dotColor;
  final bool hasLineTop;
  final bool hasLineBottom;
  final bool hasDot;
  final double? dotY;

  const _DotLinePainter({
    this.dotColor = AppTheme.textSecondary,
    this.hasLineTop = false,
    this.hasLineBottom = false,
    this.hasDot = true,
    this.dotY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor.withAlpha(80)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const centerX = 10.0;
    final dy = dotY ?? size.height / 2;
    const gap = 3.0;

    // 竖线
    if (hasLineTop) {
      canvas.drawLine(Offset(centerX, 0), Offset(centerX, dy - gap), paint);
    }
    if (hasLineBottom) {
      canvas.drawLine(Offset(centerX, dy + gap), Offset(centerX, size.height), paint);
    }

    // 圆点
    if (hasDot) {
      final dotPaint = Paint()
        ..color = dotColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(centerX, dy), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DotLinePainter old) =>
      dotColor != old.dotColor || hasLineTop != old.hasLineTop ||
      hasLineBottom != old.hasLineBottom || hasDot != old.hasDot || dotY != old.dotY;
}
