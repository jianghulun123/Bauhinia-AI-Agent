import 'dart:convert';

import '../../models/chat.dart';

/// 工具执行处理器签名
typedef ToolHandler = Future<String> Function(ToolCall tc, {int? agentId});

/// 工具分发层 — 对应概念文档 §3 的 GenericAgentHandler
///
/// 将 LLM 选择的工具名映射到具体执行函数，采用注册表模式替代 Dart 中无法使用的 Python 反射。
/// 每个工具返回 JSON 字符串结果 + StepOutcome 协议，由循环引擎统一判断终止条件。
class ToolRegistry {
  final Map<String, ToolHandler> _handlers = {};
  final List<Map<String, dynamic>> _schemas = [];

  /// 工具执行前钩子 (tool_name, tool_call) — 日志、权限检查等
  Future<void> Function(String toolName, ToolCall tc)? beforeHook;

  /// 工具执行后钩子 (tool_name, tool_call, outcome) — 日志、统计等
  Future<void> Function(String toolName, ToolCall tc, StepOutcome outcome)?
      afterHook;

  /// 注册工具：schema 供 LLM 使用，handler 执行实际逻辑
  void register(
    Map<String, dynamic> schema,
    ToolHandler handler,
  ) {
    final name = schema['function']?['name'] ?? schema['name'] ?? '';
    if (name.isNotEmpty) {
      _schemas.add(schema);
      _handlers[name] = handler;
    }
  }

  /// 所有工具 schema 列表（传给 LLM）
  List<Map<String, dynamic>> get schemas => List.unmodifiable(_schemas);

  /// 分发工具调用 → 返回 StepOutcome
  ///
  /// 对应概念文档 dispatch(tool_name, args, response) → StepOutcome
  Future<StepOutcome> dispatch(ToolCall tc, {int agentId = 0}) async {
    await beforeHook?.call(tc.name, tc);

    final handler = _handlers[tc.name];
    final String result;
    if (handler != null) {
      result = await handler(tc, agentId: agentId);
    } else {
      result = jsonEncode({
        'success': false,
        'error': '未知工具: ${tc.name}，可用工具: ${_handlers.keys.join(', ')}',
      });
    }

    final outcome = _toOutcome(tc.name, result);
    await afterHook?.call(tc.name, tc, outcome);
    return outcome;
  }

  /// 将工具执行结果转为 StepOutcome
  StepOutcome _toOutcome(String toolName, String resultJson) {
    if (toolName == 'task_complete') return StepOutcome.done;
    return StepOutcome.continue_(resultJson);
  }
}
