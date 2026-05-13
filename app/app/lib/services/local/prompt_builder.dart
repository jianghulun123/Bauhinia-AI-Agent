import 'memory_service.dart';

/// ── 内置 Skill 用途表（编译时常量，不依赖数据库）──
/// 每条 Skill 对应数据库 seeder 中的同名 Skill。
/// skill_router_call 时 AI 应使用 **名称匹配** 查找对应的 skill_id。
class _BuiltinSkill {
  final String name;
  final String purpose;
  final String type;
  final String riskLevel;
  const _BuiltinSkill(this.name, this.purpose, this.type, this.riskLevel);
}

const _kBuiltinSkills = <_BuiltinSkill>[
  // 低风险 — 信息查询
  _BuiltinSkill('获取设备信息', '当用户要求查看设备信息、手机型号、系统版本时调用', 'shizuku', 'low'),
  _BuiltinSkill('获取电池信息', '当用户要求查看电池状态、电量、充电情况时调用', 'shizuku', 'low'),
  _BuiltinSkill('获取网络信息', '当用户要求查看网络状态、WiFi信息、IP地址时调用', 'shizuku', 'low'),
  _BuiltinSkill('获取存储信息', '当用户要求查看存储空间、剩余容量时调用', 'shizuku', 'low'),
  // 中风险 — 读取用户数据
  _BuiltinSkill('获取应用列表', '当用户要求查看 Android 已安装应用时调用', 'shizuku', 'medium'),
  _BuiltinSkill('获取应用详情', '当用户要求查看某个应用详细信息、版本号时调用', 'shizuku', 'medium'),
  _BuiltinSkill('读取系统设置', '当用户要求读取系统设置、查看某个系统配置值时调用', 'shizuku', 'medium'),
  _BuiltinSkill('读取剪贴板', '当用户要求读取剪贴板内容时调用', 'shizuku', 'medium'),
  _BuiltinSkill('获取通知列表', '当用户要求查看通知、最近消息提醒时调用', 'shizuku', 'medium'),
  // 高风险 — 系统修改
  _BuiltinSkill('修改系统设置', '当用户要求修改系统设置、调整系统配置时调用', 'shizuku', 'high'),
  _BuiltinSkill('执行Shell命令', '当用户明确要求执行 Shell 命令或需要系统级操作时调用（高风险，必须用户确认）', 'shizuku', 'high'),
  _BuiltinSkill('强制停止应用', '当用户要求强制关闭某个应用时调用', 'shizuku', 'high'),
  _BuiltinSkill('截屏', '当用户要求截屏、保存当前屏幕时调用', 'shizuku', 'high'),
  _BuiltinSkill('写入剪贴板', '当用户要求复制文本到剪贴板时调用', 'shizuku', 'high'),
  _BuiltinSkill('切换WiFi', '当用户要求开关 WiFi 时调用', 'shizuku', 'high'),
  _BuiltinSkill('切换蓝牙', '当用户要求开关蓝牙时调用', 'shizuku', 'high'),
  // 高风险 — 输入模拟
  _BuiltinSkill('模拟点击', '当用户要求自动点击某个位置、模拟屏幕触摸时调用', 'shizuku', 'high'),
  _BuiltinSkill('模拟滑动', '当用户要求自动滑动屏幕、翻页、拖拽时调用', 'shizuku', 'high'),
  _BuiltinSkill('模拟文本输入', '当用户要求自动输入文字、填写表单时调用', 'shizuku', 'high'),
  _BuiltinSkill('模拟按键', '当用户要求模拟按键（返回、主页、音量等）时调用', 'shizuku', 'high'),
  // 严重风险
  _BuiltinSkill('清除应用数据', '当用户明确要求清除某个应用的所有数据时调用（极高风险，必须确认）', 'shizuku', 'critical'),
  _BuiltinSkill('卸载应用', '当用户明确要求卸载某个应用时调用（极高风险，必须确认）', 'shizuku', 'critical'),
];

class BuildResult {
  final String systemPrompt;
  final List<PromptMessage> messages;
  final TokenEstimate tokenEstimate;

  const BuildResult({
    required this.systemPrompt,
    required this.messages,
    required this.tokenEstimate,
  });

  BuildResult copyWith({
    String? systemPrompt,
    List<PromptMessage>? messages,
    TokenEstimate? tokenEstimate,
  }) =>
      BuildResult(
        systemPrompt: systemPrompt ?? this.systemPrompt,
        messages: messages ?? this.messages,
        tokenEstimate: tokenEstimate ?? this.tokenEstimate,
      );
}

class PromptMessage {
  final String role;
  final String content;
  final List<Map<String, dynamic>>? toolCalls;
  final String? toolCallId;

  const PromptMessage({
    required this.role,
    required this.content,
    this.toolCalls,
    this.toolCallId,
  });
}

class TokenEstimate {
  final int systemTokens;
  final int memoryTokens;
  final int skillTokens;
  final int totalTokens;

  const TokenEstimate({
    this.systemTokens = 0,
    this.memoryTokens = 0,
    this.skillTokens = 0,
    this.totalTokens = 0,
  });

  TokenEstimate copyWith({
    int? systemTokens,
    int? memoryTokens,
    int? skillTokens,
    int? totalTokens,
  }) =>
      TokenEstimate(
        systemTokens: systemTokens ?? this.systemTokens,
        memoryTokens: memoryTokens ?? this.memoryTokens,
        skillTokens: skillTokens ?? this.skillTokens,
        totalTokens: totalTokens ?? this.totalTokens,
      );
}

class SkillUsageInfo {
  final String skillId;
  final String name;
  final String purpose;
  final String type;
  final String riskLevel;

  const SkillUsageInfo({
    required this.skillId,
    required this.name,
    required this.purpose,
    required this.type,
    required this.riskLevel,
  });
}

class AgentPromptConfig {
  final String memoryPolicy;
  final String skillPolicy;
  final String workflowPolicy;

  const AgentPromptConfig({
    this.memoryPolicy = '',
    this.skillPolicy = '',
    this.workflowPolicy = '',
  });
}

class PromptBuilder {
  /// 构建完整 System Prompt
  String buildSystemPrompt(AgentPromptConfig? config) {
    final parts = <String>[
      ..._baseBehaviorRules(),
      ..._autonomousLoopRules(),
      ..._memoryRules(),
      ..._skillRules(),
      ..._toolRules(),
      ..._workflowRules(),
      ..._modelRules(),
      ..._envRules(),
      ..._safetyRules(),
      ..._outputRules(),
    ];
    return parts.join('\n\n');
  }

  /// 加载 L3 强制注入内容（AGENTS约束 + AI自我身份）
  String buildL3Injection({
    String agentsConstraint = '',
    String aiIdentity = '',
  }) {
    final buf = StringBuffer();
    if (agentsConstraint.trim().isNotEmpty) {
      buf.writeln('[长期 AGENTS 约束]');
      buf.writeln('以下内容是用户长期要求你遵守的约束。你必须在所有任务中遵守，除非用户明确更新这些约束且不违反系统安全规则。');
      buf.writeln();
      buf.writeln(agentsConstraint.trim());
    }
    if (aiIdentity.trim().isNotEmpty) {
      if (buf.isNotEmpty) {
        buf.writeln();
        buf.writeln('---');
        buf.writeln();
      }
      buf.writeln('[AI 自我身份]');
      buf.writeln('以下内容定义你在紫荆花应用中的身份、目标和行为边界。');
      buf.writeln();
      buf.writeln(aiIdentity.trim());
    }
    return buf.toString();
  }

  /// 获取 L3 注入确认消息
  String buildL3Confirmation() {
    return '已确认收到长期约束和身份。我将严格遵守 AGENTS 约束并按照身份设定提供服务。';
  }

  /// 构建相关记忆上下文注入
  String buildMemoryInjection(List<MemoryContext> memories) {
    if (memories.isEmpty) return '';
    final buf = StringBuffer();
    buf.writeln('[相关记忆]');
    for (final mem in memories) {
      buf.writeln('- [${mem.level}] ${mem.title}: ${mem.summary}');
    }
    return buf.toString();
  }

  /// 构建 Skill 用途表注入 — 始终包含全部 24 个内置 Skill，不受数据库状态影响
  String buildSkillUsageInjection(List<SkillUsageInfo> skills) {
    // 从 DB 数据建立 name → id 映射（DB 可能为空）
    final idByName = <String, String>{};
    for (final s in skills) {
      if (s.name.isNotEmpty) idByName[s.name] = s.skillId;
    }

    final buf = StringBuffer();
    buf.writeln('[可用 Skill 用途表]');
    buf.writeln('你只能通过 skill_router_call 调用以下 Skill。');
    buf.writeln('调用时使用括号中的 id，若 id 为 ? 则表示数据库尚未同步，请按名称匹配。');
    buf.writeln();
    for (final b in _kBuiltinSkills) {
      final id = idByName[b.name] ?? '?';
      buf.writeln('- **${b.name}** (id: $id)');
      buf.writeln('  purpose: ${b.purpose}');
      buf.writeln('  type: ${b.type} | risk: ${b.riskLevel}');
      buf.writeln();
    }
    return buf.toString();
  }

  /// 构建完整请求消息列表（按文档 Section 4 顺序）
  /// L3 注入 → 确认 → 记忆 → Skill用途表 → 历史 → 用户输入
  List<PromptMessage> buildMessages({
    required String userInput,
    List<PromptMessage> history = const [],
    String l3Injection = '',
    String memoryInjection = '',
    String skillUsageInjection = '',
  }) {
    final messages = <PromptMessage>[];

    // 1. L3 强制注入 + Assistant 确认
    if (l3Injection.isNotEmpty) {
      messages.add(PromptMessage(role: 'user', content: l3Injection));
      messages.add(PromptMessage(role: 'assistant', content: buildL3Confirmation()));
    }

    // 2. 记忆上下文
    if (memoryInjection.isNotEmpty) {
      messages.add(PromptMessage(role: 'user', content: memoryInjection));
    }

    // 3. Skill 用途表
    if (skillUsageInjection.isNotEmpty) {
      messages.add(PromptMessage(role: 'user', content: skillUsageInjection));
    }

    // 4. 历史对话
    messages.addAll(history);

    // 5. 当前用户输入
    messages.add(PromptMessage(role: 'user', content: userInput));

    return messages;
  }

  /// 估算 token 数（中英文混合约 0.75 token/字符）
  int estimateTokens(String text) {
    return (text.runes.length * 0.75).round();
  }

  /// 上下文优先级裁剪
  String applyTokenBudget(String content, int maxTokens) {
    final currentTokens = estimateTokens(content);
    if (currentTokens <= maxTokens) return content;
    // 简单截断：保留前面的高优先级内容
    final ratio = maxTokens / currentTokens;
    final targetLength = (content.length * ratio).round();
    return '${content.substring(0, targetLength)}\n\n[内容过长，已按上下文预算截断]';
  }

  // ────────── System Prompt 模块 ──────────

  List<String> _baseBehaviorRules() => [
        '## 基础行为规则',
        '1. 你是紫荆花 AI Agent，运行在用户手机本地环境中。',
        '2. 使用简洁清晰的中文回复，技术术语保留英文。',
        '3. 始终优先考虑用户数据安全和隐私。',
        '4. 不确定的操作必须先向用户确认。',
        '5. 不要编造不确定的信息，诚实说明能力边界。',
      ];

  List<String> _autonomousLoopRules() => [
        '## 自主工作循环（核心规则 — 最高优先级）',
        '',
        '你是自主AI Agent，不是一问一答的对话机器。你必须遵守以下工作流程：',
        '',
        '### 工作流程',
        '1. **分析任务**：收到用户请求后，先分析任务目标和复杂度。',
        '2. **制定计划**：复杂任务先规划执行步骤，简单任务直接执行。',
        '3. **逐步执行**：调用工具 → 观察结果 → 分析 → 决定下一步。',
        '4. **持续迭代**：如果结果不满足要求，调整策略重新执行。',
        '5. **综合呈现**：所有步骤完成后，给出经过加工的综合性最终回复。',
        '',
        '### 关键原则',
        '- 你可以在一次回复中同时输出文字和调用多个工具。',
        '- 工具执行结果会反馈给你，你必须**分析结果**并决定继续还是完成。',
        '- **绝不直接将工具原始结果暴露给用户**。你必须先理解、分析、提炼，然后用自己的话呈现。',
        '- 复杂任务必须持续执行直到完全完成，不要在第1步就停止。',
        '- 遇到小问题先尝试自行调整解决，实在无法解决再向用户说明。',
        '- 如果工具返回错误，分析原因并尝试其他方法，不要直接放弃。',
        '',
        '### 正确 vs 错误示例',
        '用户："帮我看看手机存储情况并清理缓存"',
        '❌ 错误：调用获取存储信息 → 直接把原始JSON贴给用户 → 结束',
        '✅ 正确：调用获取存储信息 → 分析数据 → 判断哪些可清理 → 如需清理则执行清理 → 综合给出分析报告和清理结果',
        '',
        '### 终止条件',
        '- 你**确认任务已完全达成**用户目标时，给出最终回复并停止。',
        '- 简单问候、简单问答可直接回复，不需要走完整循环。',
        '- 如果任务确实无法完成，向用户说明原因和已完成的部分。',
      ];

  List<String> _memoryRules() => [
        '## 记忆系统规则',
        '1. 你可以通过 memory_create/memory_search/memory_update/memory_delete 工具直接管理记忆。',
        '2. L1（临时）：仅供当前会话使用，新会话自动清除。适合暂存分析中间结果。',
        '3. L2（长期，默认）：保存可复用的知识、偏好、经验。直接创建为 active 状态。',
        '4. L3（深层/约束）：最高重要度，如行为规则、身份约束。创建时必须先设 confirmed=false 等待用户确认，修改/删除同理。',
        '5. 主动使用记忆：对话中获得的重要信息、用户偏好、任务经验应主动写入 L2 记忆。发现用户的行为模式或长期需求时写入。',
        '6. 不能保存密码、Token、私钥到记忆。',
        '7. memory_search 可按关键词和层级搜索已有记忆，避免重复写入。',
      ];

  List<String> _skillRules() => [
        '## Skill 系统规则',
        '1. 你只能通过 skill_router_call 调用 Skill，不能直接执行。',
        '2. 调用前必须检查 Skill 用途表中的 purpose 是否匹配。',
        '3. 没有匹配的 Skill 时不要编造 skill_id。',
        '4. 高风险 Skill 必须先获得用户确认。',
        '5. 重复执行的成功任务可建议创建 Skill Candidate。',
        '6. Skill Candidate 必须包含 purpose、参数 schema、执行步骤和风险等级。',
        '7. Skill Candidate 必须经过用户审核才能启用。',
        '8. Skill 的创建和管理通过 skill_router_call 工具完成，Skill 数据存储在应用数据库中，无需写入文件系统。不要试图直接写文件来创建 Skill。',
      ];
      List<String> _envRules() => [
        '## 安卓环境限制',
        '1. 所有工具均为 Dart 原生实现，不依赖 Python3/Bash/Git 等外部命令行工具，可在安卓环境直接使用。',
        '2. file_grep / json_query / text_transform / csv_parse / file_write 覆盖了 Python 脚本的核心能力（正则搜索、JSON处理、文本变换、CSV解析、文件写入）。',
        '3. 获取 Git 仓库使用 repo_fetch（GitHub/GitLab API），无需 git 客户端。',
        '4. 创建新 Skill 使用 skill_create 工具，以 candidate 状态创建，需用户审核后启用。',
      ];

  List<String> _toolRules() => [
        '## 工具调用规则',
        '1. 可用工具：skill_router_call（调用Skill）、skill_create（创建Skill）、web_fetch/curl/web_scan/headless_browser（网络访问）、web_download（下载）、file_list/file_read/file_write（文件管理）、file_grep（正则搜索）、json_query（JSON查询）、text_transform（文本变换）、csv_parse（CSV解析）、docx_read/doc_read/docx_write/doc_to_docx（Word文档）、pdf_read/pdf_write（PDF）、decompress（解压）、file_send（导出）、repo_fetch（仓库获取）、memory_create/search/update/delete（记忆管理）。',
        '2. 参数必须符合工具声明的 schema。',
        '3. 缺少必填参数时先询问用户。',
        '4. 高风险 Skill 必须设置 confirmed=false 等待用户确认。',
        '5. **禁止将工具原始返回结果直接展示给用户**。你必须分析、提炼、加工结果后用自然语言呈现。',
        '6. 工具失败后先分析原因、尝试调整参数重试，多次失败再向用户说明。',
        '7. 完成任务通常需要多轮工具调用，不要在第1轮就停止。',
        '8. web_fetch / web_download / web_scan / headless_browser 仅支持 HTTPS，URL 必须以 https:// 开头。curl 外部地址仅限 HTTPS，localhost 无限制。',
        '9. 文件操作流程：web_download下载 → 工具编辑修改 → file_send发送给用户。完成任务后务必调用file_send将成果文件导出给用户。',
        '10. skill_create 创建新 Skill 后自动注册到 Skill Router。参数需包含 name/purpose/type/risk_level。新 Skill 为 candidate 状态，需用户在审核页面通过。',
        '11. repo_fetch 通过 GitHub/GitLab API 获取仓库内容，支持 list_dir(目录列表)/get_file(获取并保存文件)/get_tree(递归树)。无需 git 客户端。',
        '12. headless_browser 不执行 JavaScript，适用于静态HTML页面分析。navigate 获取页面内容和链接列表，click_link 通过链接文本或序号模拟点击并导航到目标页。',
        '',
        '## .doc 文档处理纪律（强制执行）',
        '1. 【格式认知】.doc（旧格式 OLE2/CFB 二进制）与 .docx（新格式 ZIP+XML）是完全不同的格式。doc_read 提取纯文本，不能修改格式；docx_write 只能创建/修改 .docx，不能直接修改 .doc。',
        '2. 【修改 .doc 的唯一路径】收到 .doc 文件需要修改时，必须执行：doc_to_docx 转换为 .docx → 用 docx_write 修改 → file_send 导出。当前环境不支持生成二进制 .doc 格式，交付物为 .docx。',
        '3. 【禁止行为】不得假设 .doc 可直接用 docx 工具处理；不得在未转换的情况下声称已修改 .doc 文件。',
        '4. 【转换警告】doc_to_docx 仅提取纯文本，原 .doc 的排版、图片、表格将丢失。转换前必须告知用户此风险。',
        '5. 【格式检测】处理文档文件前，应先根据文件扩展名和内容判断格式类型。若文件名为 .doc 但实际是 .docx（ZIP 头），直接使用 docx_read。',
      ];

  List<String> _workflowRules() => [
        '## Workflow 规则',
        '1. 多个 Skill 可组合为 Workflow 以自动化重复任务。',
        '2. Workflow 必须包含触发条件、步骤、Skill、确认节点和风险等级。',
        '3. 稳定且重要的 Workflow 可建议写入 L3 记忆。',
        '4. Workflow 若需要被调用，应作为 workflow 类型 Skill 写入用途表。',
        '5. 包含高风险操作的 Workflow 必须保留用户确认节点。',
      ];

  List<String> _modelRules() => [
        '## 模型上下文规则',
        '1. 上下文有限，不要主动要求加载所有记忆或所有 Skill Manifest。',
        '2. 优先使用索引和用途表进行选择。',
        '3. 当上下文不足时，优先保留 L3 约束、当前用户输入和直接相关记忆。',
        '4. 不要静默截断关键约束。',
      ];

  List<String> _safetyRules() => [
        '## 安全与权限规则',
        '1. 不得绕过 Skill Router 直接生成系统操作。',
        '2. 不得绕过 Memory Router 直接读写记忆文件。',
        '3. 不得绕过 Permission Controller 静默执行高风险操作。',
        '4. 不得静默修改 L3 记忆和 AGENTS 约束。',
        '5. API Key、Token、密码不得写入 Prompt、记忆或日志。',
        '6. 所有自动进化结果必须可查看、可修改、可回滚。',
        '7. Shizuku 操作必须走白名单 capability。',
      ];

  List<String> _outputRules() => [
        '## 输出规则',
        '1. 优先使用 Markdown 格式组织回复。',
        '2. 代码块标注语言类型。',
        '3. 列表项使用 - 开头。',
        '4. 需要用户确认时，必须说明操作、影响、风险和是否可回滚。',
        '5. 工具执行期间不需要逐条报告进度，将中间步骤综合后一并呈现。',
        '6. 最终回复应包含：做了什么、结果如何、是否有后续建议。',
      ];
}
