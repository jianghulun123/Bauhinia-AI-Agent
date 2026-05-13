class ChatResponse {
  final String reply;
  final String thinking;
  final List<ToolCall> toolCalls;
  final List<MemoryCandidate> memoryCandidates;
  final List<SkillCandidate> skillCandidates;
  final UsageInfo usage;

  const ChatResponse({
    this.reply = '',
    this.thinking = '',
    this.toolCalls = const [],
    this.memoryCandidates = const [],
    this.skillCandidates = const [],
    this.usage = const UsageInfo(),
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) => ChatResponse(
        reply: json['reply'] as String? ?? '',
        thinking: json['thinking'] as String? ?? '',
        toolCalls: (json['tool_calls'] as List<dynamic>?)
                ?.map((e) => ToolCall.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        memoryCandidates: (json['memory_candidates'] as List<dynamic>?)
                ?.map(
                    (e) => MemoryCandidate.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        skillCandidates: (json['skill_candidates'] as List<dynamic>?)
                ?.map((e) => SkillCandidate.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        usage: json['usage'] != null
            ? UsageInfo.fromJson(json['usage'] as Map<String, dynamic>)
            : const UsageInfo(),
      );
}

class ToolCall {
  final String id;
  final String type;
  final String name;
  final String arguments;

  const ToolCall({
    this.id = '',
    this.type = '',
    this.name = '',
    this.arguments = '',
  });

  factory ToolCall.fromJson(Map<String, dynamic> json) => ToolCall(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? '',
        name: json['function']?['name'] as String? ??
            json['name'] as String? ??
            '',
        arguments: json['function']?['arguments'] as String? ??
            json['arguments'] as String? ??
            '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'name': name,
        'arguments': arguments,
      };
}

class MemoryCandidate {
  final String title;
  final String content;
  final String level;
  final int importance;

  const MemoryCandidate({
    this.title = '',
    this.content = '',
    this.level = '',
    this.importance = 0,
  });

  factory MemoryCandidate.fromJson(Map<String, dynamic> json) =>
      MemoryCandidate(
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        level: json['level'] as String? ?? '',
        importance: json['importance'] as int? ?? 0,
      );
}

class SkillCandidate {
  final String name;
  final String description;
  final String purpose;
  final String type;
  final String riskLevel;

  const SkillCandidate({
    this.name = '',
    this.description = '',
    this.purpose = '',
    this.type = '',
    this.riskLevel = '',
  });

  factory SkillCandidate.fromJson(Map<String, dynamic> json) => SkillCandidate(
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        purpose: json['purpose'] as String? ?? '',
        type: json['type'] as String? ?? '',
        riskLevel: json['risk_level'] as String? ?? '',
      );
}

class UsageInfo {
  final int inputTokens;
  final int outputTokens;

  const UsageInfo({this.inputTokens = 0, this.outputTokens = 0});

  factory UsageInfo.fromJson(Map<String, dynamic> json) => UsageInfo(
        inputTokens: json['input_tokens'] as int? ?? 0,
        outputTokens: json['output_tokens'] as int? ?? 0,
      );
}

/// 工具执行结果协议 — 循环引擎据此判断是否继续/终止
class StepOutcome {
  /// 工具执行返回的数据
  final dynamic data;
  /// null=任务完成终止 | ""=无特殊提示继续 | 文本=下一轮提示
  final String? nextPrompt;
  /// true=立即中断循环（用户取消 / 致命错误）
  final bool shouldExit;

  const StepOutcome({
    this.data,
    this.nextPrompt = '',
    this.shouldExit = false,
  });

  /// 任务完成：终止循环
  static const done = StepOutcome(nextPrompt: null);

  /// 继续循环，无额外提示
  static StepOutcome continue_(dynamic data) =>
      StepOutcome(data: data, nextPrompt: '');

  /// 立即退出（用户中断等）
  static StepOutcome exit(dynamic data) =>
      StepOutcome(data: data, shouldExit: true, nextPrompt: null);

  /// 继续循环，但注入额外提示
  static StepOutcome prompt(String prompt, {dynamic data}) =>
      StepOutcome(data: data, nextPrompt: prompt);
}
