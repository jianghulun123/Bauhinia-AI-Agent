/// 上下文窗口管理器 — 对应概念文档 §4.2 历史管理策略
///
/// 在移动端 token 预算更紧的约束下，提供上下文窗口裁剪能力：
/// - 保留 system prompt + 最近 N 轮对话
/// - 超出预算时从最早的消息开始丢弃
/// - 裁剪时优先丢弃旧轮次，保留 L3 约束注入
class ContextManager {
  /// 默认最大 token 预算
  static const int defaultMaxTokens = 24000;

  /// 最少保留轮数（即使超出预算也至少保留）
  static const int minTurns = 3;

  final int maxTokens;

  const ContextManager({this.maxTokens = defaultMaxTokens});

  /// 估算消息列表 token 数（中英文混合约 0.75 token/字符）
  int estimateTokens(Map<String, dynamic> msg) {
    final content = (msg['content'] as String?) ?? '';
    var chars = content.length;
    // tool_calls 中的参数也计入
    final toolCalls = msg['tool_calls'];
    if (toolCalls is List) {
      for (final tc in toolCalls) {
        if (tc is Map<String, dynamic>) {
          final args = tc['function']?['arguments'] ?? tc['arguments'] ?? '';
          chars += args.toString().length;
        }
      }
    }
    return (chars * 0.75).round();
  }

  int totalTokens(List<Map<String, dynamic>> messages) {
    var total = 0;
    for (final m in messages) {
      total += estimateTokens(m);
    }
    return total;
  }

  /// 裁剪消息列表到 token 预算内
  ///
  /// 策略：
  /// 1. system 消息始终保留
  /// 2. 从最早的非 system 消息开始裁剪
  /// 3. 至少保留最后 minTurns 个 assistant 回合
  List<Map<String, dynamic>> trim(List<Map<String, dynamic>> messages) {
    if (messages.isEmpty) return messages;

    final systemMsgs = messages.where((m) => m['role'] == 'system').toList();
    var nonSystem = messages.where((m) => m['role'] != 'system').toList();

    final systemTokens = totalTokens(systemMsgs);
    var availableTokens = maxTokens - systemTokens;
    if (availableTokens < 0) availableTokens = maxTokens ~/ 2;

    // 从尾部倒推，保留尽可能多的最近消息
    var kept = <Map<String, dynamic>>[];
    var usedTokens = 0;
    var assistantCount = 0;

    for (var i = nonSystem.length - 1; i >= 0; i--) {
      final t = estimateTokens(nonSystem[i]);
      final isAssistant = nonSystem[i]['role'] == 'assistant';
      final withinBudget = usedTokens + t <= availableTokens;
      final underMinTurns = assistantCount < minTurns;

      if (withinBudget || underMinTurns) {
        kept.insert(0, nonSystem[i]);
        usedTokens += t;
        if (isAssistant) assistantCount++;
      } else {
        break;
      }
    }

    return [...systemMsgs, ...kept];
  }

  /// 构建下一轮提示 — 对应概念文档 §5.2 turn_end_callback
  ///
  /// 注入当前进度和系统提示，确保 AI 不丢失上下文
  String buildNextPrompt({
    String? workingMemory,
    int currentTurn = 0,
    int maxTurns = 50,
  }) {
    final buf = StringBuffer();
    buf.writeln('[系统提示]');
    buf.writeln('当前为第 $currentTurn / $maxTurns 轮工具调用。');

    if (workingMemory != null && workingMemory.isNotEmpty) {
      buf.writeln();
      buf.writeln('[工作记忆]');
      buf.writeln(workingMemory);
    }

    buf.writeln();
    buf.writeln('请基于以上工具执行结果继续完成任务。如果任务已完成，调用 task_complete 工具结束。');

    return buf.toString();
  }
}
