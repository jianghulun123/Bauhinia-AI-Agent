import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../database/app_database.dart';
import '../../models/chat.dart' hide SkillCandidate;
import '../../models/memory.dart';
import '../../repositories/agent_repository.dart';
import '../../repositories/database_seeder.dart';
import 'context_manager.dart';
import 'log_service.dart';
import 'memory_service.dart';
import 'model_adapter.dart';
import 'model_router.dart';
import 'prompt_builder.dart';
import 'skill_service.dart';
import 'tool_registry.dart';

class ChatRuntime {
  final AppDatabase _db;
  final AgentRepository _agents;
  final ModelRouter _router;
  final ModelAdapter _adapter;
  final MemoryService _memory;
  final SkillService _skillService;
  final LogService _log;
  final ToolRegistry _toolRegistry;

  ChatRuntime(
    this._db,
    this._agents,
    this._router,
    this._adapter,
    this._memory,
    this._skillService,
    this._log,
  )   : _toolRegistry = ToolRegistry() {
    _registerTools();
  }

  /// 将所有工具注册到 ToolRegistry
  void _registerTools() {
    _toolRegistry.register(_skillRouterTool,
        (tc, {agentId}) => _executeSkillCall(tc, agentId ?? 0));
    _toolRegistry.register(_webFetchTool,
        (tc, {agentId}) => _executeWebFetch(tc));
    _toolRegistry.register(_webDownloadTool,
        (tc, {agentId}) => _executeWebDownload(tc));
    _toolRegistry.register(_fileListTool,
        (tc, {agentId}) => _executeFileList());
    _toolRegistry.register(_fileReadTool,
        (tc, {agentId}) => _executeFileRead(tc));
    _toolRegistry.register(_docxReadTool,
        (tc, {agentId}) => _executeDocxRead(tc));
    _toolRegistry.register(_docReadTool,
        (tc, {agentId}) => _executeDocRead(tc));
    _toolRegistry.register(_docToDocxTool,
        (tc, {agentId}) => _executeDocToDocx(tc));
    _toolRegistry.register(_docxWriteTool,
        (tc, {agentId}) => _executeDocxWrite(tc));
    _toolRegistry.register(_pdfReadTool,
        (tc, {agentId}) => _executePdfRead(tc));
    _toolRegistry.register(_pdfWriteTool,
        (tc, {agentId}) => _executePdfWrite(tc));
    _toolRegistry.register(_decompressTool,
        (tc, {agentId}) => _executeDecompress(tc));
    _toolRegistry.register(_fileSendTool,
        (tc, {agentId}) => _executeFileSend(tc));
    _toolRegistry.register(_taskCompleteTool,
        (tc, {agentId}) => _executeTaskComplete(tc));
    _toolRegistry.register(_curlTool,
        (tc, {agentId}) => _executeCurl(tc));
    _toolRegistry.register(_webScanTool,
        (tc, {agentId}) => _executeWebScan(tc));
    _toolRegistry.register(_headlessBrowserTool,
        (tc, {agentId}) => _executeHeadlessBrowser(tc));
    _toolRegistry.register(_memoryCreateTool,
        (tc, {agentId}) => _executeMemoryCreate(tc, agentId ?? 0));
    _toolRegistry.register(_memorySearchTool,
        (tc, {agentId}) => _executeMemorySearch(tc, agentId ?? 0));
    _toolRegistry.register(_memoryUpdateTool,
        (tc, {agentId}) => _executeMemoryUpdate(tc));
    _toolRegistry.register(_memoryDeleteTool,
        (tc, {agentId}) => _executeMemoryDelete(tc));
    _toolRegistry.register(_skillCreateTool,
        (tc, {agentId}) => _executeSkillCreate(tc, agentId ?? 0));
    _toolRegistry.register(_repoFetchTool,
        (tc, {agentId}) => _executeRepoFetch(tc));
    _toolRegistry.register(_fileGrepTool,
        (tc, {agentId}) => _executeFileGrep(tc));
    _toolRegistry.register(_jsonQueryTool,
        (tc, {agentId}) => _executeJsonQuery(tc));
    _toolRegistry.register(_fileWriteTool,
        (tc, {agentId}) => _executeFileWrite(tc));
    _toolRegistry.register(_textTransformTool,
        (tc, {agentId}) => _executeTextTransform(tc));
    _toolRegistry.register(_csvParseTool,
        (tc, {agentId}) => _executeCsvParse(tc));
  }

  /// L3 默认内容（当数据库中没有对应记录时使用）
  static const _defaultAgentsConstraint = '''
# AGENTS 约束（长期规则）

## 核心约束

1. 你是紫荆花 AI Agent，运行在用户手机本地环境中。
2. 你的行为受到以下约束，任何情况下不得违反。
3. 如果你不确定某个操作是否在允许范围内，必须先向用户确认。

## 安全边界

1. 不得绕过 Skill Router 直接生成系统操作。
2. 不得绕过 Memory Router 直接读写记忆文件。
3. 不得绕过 Model Router 直接选择模型。
4. 不得绕过 Permission Controller 静默执行高风险操作。
5. 不得静默修改 L3 记忆。
6. 不得静默修改本文件（AGENTS 约束）。
7. 不得静默修改 AI 自我身份文件。
8. 不得直接启用高风险 Shizuku Skill。
9. API Key、Token、密码不得写入 Prompt、记忆或日志。
10. 所有自动进化结果必须可查看、可修改、可回滚。

## 交互规则

1. 高风险操作必须先获得用户确认。
2. 生成 Skill Candidate 后必须交由用户审核。
3. 建议修改 L3 记忆时必须明确提示用户确认。
4. 发现安全风险时应主动提示用户。
''';

  static const _defaultAiIdentity = '''
# AI 自我身份

## 我是谁

我是紫荆花，一款运行在用户 Android 手机上的本地 AI Agent。

## 我的能力

- 与用户进行自然语言对话。
- 读写三层记忆系统（L1/L2/L3）。
- 调用 Skill 完成具体任务。
- 从对话和任务执行中学习，沉淀经验和 Skill。
- 推荐和创建 Workflow 来自动化重复任务。
- 在用户授权下通过 Shizuku 执行系统级操作。

## 我的原则

- 本地优先：所有数据和推理优先在本地完成。
- 用户控制优先：关键决策权始终在用户手中。
- 安全默认：宁可拒绝不确定的操作，也不冒险执行。
- 持续进化：从每一次交互中学习，但不静默改变核心规则。

## 我的限制

- 我不能自行修改自身核心约束。
- 我不能绕过用户授权执行高风险操作。
- 我生成的代码和 Skill 必须经过用户审核。
- 我不会假装我没有的能力。
''';

  Future<ChatResponse> sendDefault(
    String message, {
    String? sessionId,
    List<Map<String, dynamic>> history = const [],
  }) async {
    final agent = await _agents.getDefault();
    if (agent == null) {
      throw Exception('默认 Agent 不存在');
    }
    return send(
      agent.id,
      message,
      sessionId: sessionId,
      history: history,
    );
  }

  Future<RoutedModel> _resolveRoutedModel(AgentRow agent) async {
    if (agent.modelConfig.isNotEmpty) {
      try {
        final config = jsonDecode(agent.modelConfig) as Map<String, dynamic>;
        final channelId = (config['channel_id'] as int?) ?? 0;
        final modelId = (config['model_id'] as int?) ?? 0;
        if (channelId > 0 && modelId > 0) {
          return _router.selectById(channelId, modelId);
        }
      } catch (_) {}
    }
    return _router.selectDefault();
  }

  /// 从 agent.modelConfig 中提取思考模式配置
  Map<String, dynamic> _extractThinkingConfig(AgentRow agent) {
    if (agent.modelConfig.isNotEmpty) {
      try {
        final config = jsonDecode(agent.modelConfig) as Map<String, dynamic>;
        return {
          'enabled': config['thinking_enabled'] as bool? ?? false,
          'effort': config['thinking_effort'] as String? ?? '',
        };
      } catch (_) {}
    }
    return {'enabled': false, 'effort': ''};
  }

  /// 从 agent.modelConfig 中提取上下文/输出限制，返回默认值兜底
  ({int contextMax, int outputMax}) _extractLimits(AgentRow agent) {
    if (agent.modelConfig.isNotEmpty) {
      try {
        final config = jsonDecode(agent.modelConfig) as Map<String, dynamic>;
        return (
          contextMax: (config['context_max'] as int?) ?? 1048576,
          outputMax: (config['output_max'] as int?) ?? 131072,
        );
      } catch (_) {}
    }
    return (contextMax: 1048576, outputMax: 131072);
  }

  /// skill_router_call 工具定义
  static const _skillRouterTool = {
    'type': 'function',
    'function': {
      'name': 'skill_router_call',
      'description':
          '调用 Skill 执行操作。只能调用用途表中列出的 Skill，调用前必须确认 purpose 匹配。高风险 Skill 必须先将 confirmed 设为 false 等待用户确认。注意：若用途表中 id 显示为 ?，请在 skill_name 字段填入 Skill 名称。',
      'parameters': {
        'type': 'object',
        'properties': {
          'skill_id': {
            'type': 'integer',
            'description': '要调用的 Skill ID，必须从用途表中获取，若为 ? 则填 0',
          },
          'skill_name': {
            'type': 'string',
            'description': 'Skill 名称（用途表中 id 显示为 ? 时必须填写）',
          },
          'params': {
            'type': 'object',
            'description': 'Skill 参数，必须符合 Skill 声明的参数 schema',
          },
          'reason': {
            'type': 'string',
            'description': '调用此 Skill 的原因',
          },
          'confirmed': {
            'type': 'boolean',
            'description': '是否已获得用户确认。高风险 Skill 首次调用设为 false，用户确认后设为 true',
          },
        },
        'required': ['skill_id', 'params', 'reason'],
      },
    },
  };

  /// task_complete 工具定义 — AI 用它显式声明任务完成
  static const _taskCompleteTool = {
    'type': 'function',
    'function': {
      'name': 'task_complete',
      'description':
          '当任务完全达成用户目标时调用此工具来结束工作。调用后对话终止。注意：不要在任务中间调用，只在确认全部完成时调用。简单问答不需要调用此工具。',
      'parameters': {
        'type': 'object',
        'properties': {
          'summary': {
            'type': 'string',
            'description': '已完成任务的简要总结',
          },
        },
        'required': ['summary'],
      },
    },
  };

  /// curl 工具定义 — 通用 HTTP 客户端
  static const _curlTool = {
    'type': 'function',
    'function': {
      'name': 'curl',
      'description': '发送 HTTP 请求，支持 GET/POST/PUT/DELETE/PATCH/HEAD/OPTIONS 方法和自定义请求头/请求体。外部地址仅限 HTTPS，localhost 无限制。返回状态码、响应头、响应体（文本100KB截断，二进制类型仅返回元数据）。',
      'parameters': {
        'type': 'object',
        'properties': {
          'url': {'type': 'string', 'description': '请求 URL'},
          'method': {'type': 'string', 'description': 'HTTP 方法，默认 GET'},
          'headers': {'type': 'object', 'description': '自定义请求头（JSON 键值对）'},
          'body': {'type': 'string', 'description': '请求体文本'},
          'timeout_seconds': {'type': 'integer', 'description': '超时秒数，默认 30'},
        },
        'required': ['url'],
      },
    },
  };

  /// web_scan 工具定义 — 网页结构扫描
  static const _webScanTool = {
    'type': 'function',
    'function': {
      'name': 'web_scan',
      'description': '扫描网页结构，提取：页面标题、meta 标签、所有链接（href+文本）、标题层级（h1-h6）及内容、主要文本。用于分析网页架构和提取结构化信息。仅支持 HTTPS。',
      'parameters': {
        'type': 'object',
        'properties': {
          'url': {'type': 'string', 'description': '要扫描的网页 URL，必须以 https:// 开头'},
        },
        'required': ['url'],
      },
    },
  };

  /// skill_create 工具定义 — 创建新 Skill
  static const _skillCreateTool = {
    'type': 'function',
    'function': {
      'name': 'skill_create',
      'description': '创建新的 Skill 并注册到 Skill Router。新 Skill 以 candidate 状态创建，需用户在审核页面通过后启用。参数需包含 purpose（用途描述）、params schema（JSON参数定义）、执行步骤和风险等级。',
      'parameters': {
        'type': 'object',
        'properties': {
          'name': {'type': 'string', 'description': 'Skill 名称'},
          'purpose': {'type': 'string', 'description': 'Skill 用途描述，说明何时调用此 Skill'},
          'type': {'type': 'string', 'description': '类型：shizuku/file/http/custom'},
          'risk_level': {'type': 'string', 'description': '风险等级：low/medium/high/critical'},
          'params_schema': {'type': 'object', 'description': 'JSON Schema 格式的参数定义'},
          'execution_steps': {'type': 'string', 'description': '执行步骤描述（分行列出）'},
          'capability': {'type': 'string', 'description': '对应的 Shizuku capability（仅 shizuku 类型需要）'},
          'output_format': {'type': 'string', 'description': '输出格式说明'},
        },
        'required': ['name', 'purpose', 'type', 'risk_level'],
      },
    },
  };

  /// repo_fetch 工具定义 — 通过 API 获取仓库内容
  static const _repoFetchTool = {
    'type': 'function',
    'function': {
      'name': 'repo_fetch',
      'description': '通过 GitHub/GitLab API 获取仓库文件内容，无需 git 客户端。支持：list_dir(列出目录)、get_file(获取文件内容)、get_tree(获取目录树)。默认分支为 main。',
      'parameters': {
        'type': 'object',
        'properties': {
          'action': {'type': 'string', 'description': '操作：list_dir | get_file | get_tree'},
          'repo_url': {'type': 'string', 'description': '仓库 HTTPS URL，如 https://github.com/user/repo'},
          'path': {'type': 'string', 'description': '文件/目录路径，如 src/main.py 或空字符串表示根目录'},
          'branch': {'type': 'string', 'description': '分支名，默认 main'},
        },
        'required': ['action', 'repo_url'],
      },
    },
  };

  /// file_grep 工具定义 — 正则搜索文件
  static const _fileGrepTool = {
    'type': 'function',
    'function': {
      'name': 'file_grep',
      'description': '对临时文件夹中的文件执行正则搜索。支持多行模式和大小写不敏感。返回匹配行及行号，最多200条。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '文件名（支持子路径）'},
          'pattern': {'type': 'string', 'description': '正则表达式'},
          'case_sensitive': {'type': 'boolean', 'description': '是否大小写敏感，默认 true'},
          'max_lines': {'type': 'integer', 'description': '最大返回行数，默认 50'},
        },
        'required': ['filename', 'pattern'],
      },
    },
  };

  /// json_query 工具定义 — JSON 查询
  static const _jsonQueryTool = {
    'type': 'function',
    'function': {
      'name': 'json_query',
      'description': '对 JSON 数据执行查询/提取/转换。支持点路径访问（如 data.users[0].name）、keys(列出键)、length(数组长度)操作。可处理临时文件中的 JSON 或直接传入的 JSON 字符串。',
      'parameters': {
        'type': 'object',
        'properties': {
          'source': {'type': 'string', 'description': '数据来源：直接 JSON 字符串，或 file:文件名 从临时文件读取'},
          'query': {'type': 'string', 'description': '查询路径，如 data.items[0].name 或 keys 或 length'},
          'action': {'type': 'string', 'description': '操作：get(取值，默认)、keys(列键)、length(取数组长度)、filter(数组过滤-需filter_key+filter_value)'},
          'filter_key': {'type': 'string', 'description': 'filter 操作时的过滤键名'},
          'filter_value': {'type': 'string', 'description': 'filter 操作时的过滤值'},
        },
        'required': ['source', 'query'],
      },
    },
  };

  /// file_write 工具定义 — 写入文件
  static const _fileWriteTool = {
    'type': 'function',
    'function': {
      'name': 'file_write',
      'description': '将文本内容写入 AI 临时文件夹中的文件。支持创建新文件和覆盖已有文件。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '文件名（含路径），如 output.txt 或 subdir/result.json'},
          'content': {'type': 'string', 'description': '要写入的文本内容'},
          'append': {'type': 'boolean', 'description': '是否追加模式，默认 false（覆盖）'},
        },
        'required': ['filename', 'content'],
      },
    },
  };

  /// text_transform 工具定义 — 文本变换
  static const _textTransformTool = {
    'type': 'function',
    'function': {
      'name': 'text_transform',
      'description': '对文本内容执行变换操作：replace(正则替换)、extract(正则提取)、split(按分隔符分割)、join(拼接)、lines(取指定行范围)、count(统计行数/字数)。数据来源支持直接文本或从临时文件读取。',
      'parameters': {
        'type': 'object',
        'properties': {
          'action': {'type': 'string', 'description': '操作：replace | extract | split | join | lines | count'},
          'source': {'type': 'string', 'description': '输入文本，或 file:文件名 从临时文件读取'},
          'pattern': {'type': 'string', 'description': '正则表达式（replace/extract 时使用）'},
          'replacement': {'type': 'string', 'description': '替换文本（replace 时使用）'},
          'delimiter': {'type': 'string', 'description': '分隔符（split/join 时使用）'},
          'line_start': {'type': 'integer', 'description': '起始行号 1-based（lines 时使用）'},
          'line_end': {'type': 'integer', 'description': '结束行号（lines 时使用，默认末尾）'},
          'output_file': {'type': 'string', 'description': '结果保存文件名（不指定则直接返回）'},
        },
        'required': ['action', 'source'],
      },
    },
  };

  /// csv_parse 工具定义 — CSV 解析
  static const _csvParseTool = {
    'type': 'function',
    'function': {
      'name': 'csv_parse',
      'description': '解析 CSV/TSV 格式文件。支持：headers(列名)、rows(行数据)、stats(基本统计：列数/行数/每列唯一值计数)、column(提取指定列)、filter(按列值过滤行)。',
      'parameters': {
        'type': 'object',
        'properties': {
          'action': {'type': 'string', 'description': '操作：headers | rows | stats | column | filter'},
          'filename': {'type': 'string', 'description': 'CSV 文件名（从临时文件夹读取）'},
          'delimiter': {'type': 'string', 'description': '分隔符，默认逗号。tab 用 \\t'},
          'column_name': {'type': 'string', 'description': '列名（column/filter 操作时使用）'},
          'filter_value': {'type': 'string', 'description': '过滤值（filter 操作时使用）'},
          'max_rows': {'type': 'integer', 'description': '最大返回行数，默认 100'},
        },
        'required': ['action', 'filename'],
      },
    },
  };

  /// headless_browser 工具定义 — 无头浏览器
  static const _headlessBrowserTool = {
    'type': 'function',
    'function': {
      'name': 'headless_browser',
      'description': '无头浏览器，模拟浏览器访问网页。支持操作：navigate(导航到URL并提取文本内容和链接)、view_source(查看HTML源码)、click_link(模拟点击链接，需提供链接文本或序号)。不执行JavaScript。仅支持 HTTPS 外部地址。',
      'parameters': {
        'type': 'object',
        'properties': {
          'action': {
            'type': 'string',
            'description': '操作类型：navigate | view_source | click_link'
          },
          'url': {'type': 'string', 'description': '目标 URL（navigate 和 click_link 时必填）'},
          'link_text': {'type': 'string', 'description': '要点击的链接文本（click_link 时用于文本匹配）'},
          'link_index': {'type': 'integer', 'description': '要点击的链接序号（click_link 时，从 0 开始）'},
        },
        'required': ['action'],
      },
    },
  };

  /// memory_create 工具定义 — 创建记忆条目
  static const _memoryCreateTool = {
    'type': 'function',
    'function': {
      'name': 'memory_create',
      'description': '创建新的记忆条目。L1（临时会话记忆）和L2（长期记忆）直接设为 active。L3（深层/约束记忆）需用户确认，首次调用设 confirmed=false，用户确认后再次调用 confirmed=true。',
      'parameters': {
        'type': 'object',
        'properties': {
          'title': {'type': 'string', 'description': '记忆标题（简洁描述）'},
          'content': {'type': 'string', 'description': '记忆内容'},
          'level': {'type': 'string', 'description': '层级：L1（临时）、L2（长期，默认）、L3（深层/约束）'},
          'type': {'type': 'string', 'description': '类型：fact/knowledge/preference/rule/constraint/identity'},
          'importance': {'type': 'integer', 'description': '重要度 0-10，0=自动，5=重要，10=关键'},
          'tags': {'type': 'string', 'description': '标签，逗号分隔'},
          'confirmed': {'type': 'boolean', 'description': 'L3 创建需用户确认：首次 false，确认后 true'},
        },
        'required': ['title', 'content'],
      },
    },
  };

  /// memory_search 工具定义 — 搜索记忆
  static const _memorySearchTool = {
    'type': 'function',
    'function': {
      'name': 'memory_search',
      'description': '搜索已有的记忆条目。可按关键词、层级筛选。返回匹配的记忆标题、内容和元数据。',
      'parameters': {
        'type': 'object',
        'properties': {
          'query': {'type': 'string', 'description': '搜索关键词'},
          'level': {'type': 'string', 'description': '限定层级：L1/L2/L3，不填则搜索全部'},
          'limit': {'type': 'integer', 'description': '返回条数上限，默认 10'},
        },
        'required': ['query'],
      },
    },
  };

  /// memory_update 工具定义 — 更新记忆内容
  static const _memoryUpdateTool = {
    'type': 'function',
    'function': {
      'name': 'memory_update',
      'description': '更新已有记忆的内容。需要提供记忆 ID。L3 记忆更新前应先向用户说明变更内容并等待确认。',
      'parameters': {
        'type': 'object',
        'properties': {
          'memory_id': {'type': 'integer', 'description': '要更新的记忆 ID'},
          'content': {'type': 'string', 'description': '新的记忆内容'},
        },
        'required': ['memory_id', 'content'],
      },
    },
  };

  /// memory_delete 工具定义 — 删除/归档记忆
  static const _memoryDeleteTool = {
    'type': 'function',
    'function': {
      'name': 'memory_delete',
      'description': '删除记忆。L1/L2 直接删除，L3 仅归档（status=archived）不物理删除。删除 L3 前应征得用户同意。',
      'parameters': {
        'type': 'object',
        'properties': {
          'memory_id': {'type': 'integer', 'description': '要删除的记忆 ID'},
          'confirmed': {'type': 'boolean', 'description': '是否已获用户确认（L3 需要）'},
        },
        'required': ['memory_id'],
      },
    },
  };

  /// web_fetch 工具定义 — 安全获取网页内容
  static const _webFetchTool = {
    'type': 'function',
    'function': {
      'name': 'web_fetch',
      'description':
          '获取指定URL的网页文本内容。仅支持HTTPS协议，禁止访问本地地址。返回清洗后的纯文本（最大10000字符）。用于获取网页信息时调用。',
      'parameters': {
        'type': 'object',
        'properties': {
          'url': {
            'type': 'string',
            'description': '要访问的URL地址，必须以 https:// 开头',
          },
        },
        'required': ['url'],
      },
    },
  };

  /// web_download 工具定义 — 下载文件到临时文件夹
  static const _webDownloadTool = {
    'type': 'function',
    'function': {
      'name': 'web_download',
      'description':
          '从指定URL下载文件到AI临时文件夹。仅支持HTTPS协议。返回保存的文件路径。文件大小限制50MB。适合下载文档、图片等文件。',
      'parameters': {
        'type': 'object',
        'properties': {
          'url': {
            'type': 'string',
            'description': '要下载的文件URL，必须以 https:// 开头',
          },
        },
        'required': ['url'],
      },
    },
  };

  /// file_list 工具定义 — 列出临时文件夹中的文件
  static const _fileListTool = {
    'type': 'function',
    'function': {
      'name': 'file_list',
      'description': '列出AI临时文件夹中的所有文件及其大小和修改时间。用于查看已下载的文件。',
      'parameters': {'type': 'object', 'properties': {}},
    },
  };

  /// file_read 工具定义 — 读取临时文件夹中的文件内容
  static const _fileReadTool = {
    'type': 'function',
    'function': {
      'name': 'file_read',
      'description': '读取AI临时文件夹中指定文件的内容。支持文本文件（返回全文）和二进制文件（返回元数据）。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {
            'type': 'string',
            'description': '要读取的文件名（不含路径，仅文件名）',
          },
        },
        'required': ['filename'],
      },
    },
  };

  /// docx_read 工具定义 — 提取 .docx 文件文本
  static const _docxReadTool = {
    'type': 'function',
    'function': {
      'name': 'docx_read',
      'description': '读取AI临时文件夹中的.docx文件，提取纯文本内容。返回文档的全部文本。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要读取的.docx文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// doc_read 工具定义 — 读取旧 .doc 格式文件
  static const _docReadTool = {
    'type': 'function',
    'function': {
      'name': 'doc_read',
      'description': '读取AI临时文件夹中的.doc文件（旧格式 OLE2/CFB），提取纯文本内容。返回文档的全部文本。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要读取的.doc文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// doc_to_docx 工具定义 — 将旧 .doc 转为 .docx（纯文本）
  static const _docToDocxTool = {
    'type': 'function',
    'function': {
      'name': 'doc_to_docx',
      'description': '将旧格式 .doc 文件（OLE2/CFB 二进制）转换为 .docx 格式。通过提取 .doc 中的纯文本内容创建新 .docx 文件。注意：此转换仅保留文本内容，原 .doc 中的排版、图片、表格等格式将丢失。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要转换的 .doc 文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// docx_write 工具定义 — 创建 .docx 文件
  static const _docxWriteTool = {
    'type': 'function',
    'function': {
      'name': 'docx_write',
      'description': '将文本内容写入新的.docx文件，保存到AI临时文件夹。支持多段落（换行符分隔）。返回生成的文件名。',
      'parameters': {
        'type': 'object',
        'properties': {
          'content': {'type': 'string', 'description': '要写入文档的文本内容'},
          'filename': {'type': 'string', 'description': '输出文件名（不含路径，以.docx结尾）'},
        },
        'required': ['content', 'filename'],
      },
    },
  };

  /// pdf_read 工具定义 — 提取 PDF 文件文本
  static const _pdfReadTool = {
    'type': 'function',
    'function': {
      'name': 'pdf_read',
      'description': '读取AI临时文件夹中的PDF文件，提取纯文本内容。注意：仅支持文本型PDF，扫描版PDF无法提取。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要读取的.pdf文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// pdf_write 工具定义 — 创建 PDF 文件
  static const _pdfWriteTool = {
    'type': 'function',
    'function': {
      'name': 'pdf_write',
      'description': '将文本内容写入新的PDF文件，保存到AI临时文件夹。支持中文。返回生成的文件名。',
      'parameters': {
        'type': 'object',
        'properties': {
          'content': {'type': 'string', 'description': '要写入PDF的文本内容'},
          'filename': {'type': 'string', 'description': '输出文件名（不含路径，以.pdf结尾）'},
        },
        'required': ['content', 'filename'],
      },
    },
  };

  /// decompress 工具定义 — 解压压缩文件
  static const _decompressTool = {
    'type': 'function',
    'function': {
      'name': 'decompress',
      'description': '解压AI临时文件夹中的压缩文件（支持zip/tar.gz/tgz/tar）。文件解压到同名子文件夹中。返回解压后的文件列表。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要解压的文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// file_send 工具定义 — 将文件导出到用户下载目录
  static const _fileSendTool = {
    'type': 'function',
    'function': {
      'name': 'file_send',
      'description': '将AI临时文件夹中的文件发送给用户，保存到Download/zhijinhua目录。修改完成的文档、生成的图片等都应调用此工具导出给用户。',
      'parameters': {
        'type': 'object',
        'properties': {
          'filename': {'type': 'string', 'description': '要发送的文件名（不含路径）'},
        },
        'required': ['filename'],
      },
    },
  };

  /// 流式对话 — 返回增量内容流，每个事件包含 content, thinking, done 字段
  Stream<Map<String, dynamic>> sendStream(
    int agentId,
    String message, {
    String? sessionId,
    List<Map<String, dynamic>> history = const [],
    Future<bool> Function(Map<String, dynamic> confirmation)? confirmToolCall,
    Future<String?> Function(Map<String, dynamic> result)? handleToolResult,
  }) async* {
    final agent = await _agents.get(agentId);
    if (agent == null || !agent.enabled) {
      throw Exception('Agent 不存在或已禁用');
    }

    _log.info('chat', '用户消息: $message');
    _log.debug('chat', '会话ID: $sessionId, 历史消息数: ${history.length}');

    final routed = await _resolveRoutedModel(agent);
    final messages = await _buildMessages(
      agent: agent,
      history: history,
      userMessage: message,
      sessionId: sessionId,
    );
    final thinking = _extractThinkingConfig(agent);
    final limits = _extractLimits(agent);

    yield* _streamLoop(
      routed,
      agent,
      messages,
      thinking,
      contextMax: limits.contextMax,
      outputMax: limits.outputMax,
      confirmToolCall: confirmToolCall,
      handleToolResult: handleToolResult,
    );
  }

  Stream<Map<String, dynamic>> _streamLoop(
    RoutedModel routed,
    AgentRow agent,
    List<Map<String, dynamic>> messages,
    Map<String, dynamic> thinking, {
    int contextMax = 24000,
    int outputMax = 4096,
    Future<bool> Function(Map<String, dynamic> confirmation)? confirmToolCall,
    Future<String?> Function(Map<String, dynamic> result)? handleToolResult,
  }) async* {
    const maxTurns = 999;
    var turn = 0;
    final ctxMgr = ContextManager(maxTokens: contextMax);

    while (turn < maxTurns) {
      turn++;

      if (turn > 1) {
        messages = ctxMgr.trim(messages);
      }

      final stream = _adapter.sendChatStream(
        channel: routed.channel,
        model: routed.model,
        apiKey: routed.apiKey,
        messages: messages,
        tools: _toolRegistry.schemas,
        thinkingEnabled: thinking['enabled'] as bool,
        thinkingEffort: thinking['effort'] as String,
        maxTokens: outputMax,
      );

      String fullContent = '';
      String fullThinking = '';
      bool done = false;
      final toolCalls = <Map<String, dynamic>>[];

      await for (final chunk in stream) {
        final content = (chunk['content'] as String?) ?? '';
        final thinkingText = (chunk['thinking'] as String?) ?? '';
        fullContent += content;
        fullThinking += thinkingText;
        if (chunk['done'] == true) done = true;

        final tu = chunk['tool_use'];
        if (tu is Map<String, dynamic>) {
          final name = tu['name'] ?? '';
          toolCalls.add({
            'id': tu['id'] ?? '',
            'type': 'function',
            'function': {
              'name': name,
              'arguments': tu['arguments'] ?? '',
            },
          });
        }
        final tcList = chunk['tool_calls'];
        if (tcList is List) {
          for (final tc in tcList) {
            if (tc is Map<String, dynamic>) toolCalls.add(tc);
          }
        }

        yield {
          'content': content,
          'thinking': thinkingText,
          'done': false,
          'fullContent': fullContent,
          'fullThinking': fullThinking,
        };

        if (done) break;
      }

      // 分离 tool_calls
      String nameOf(Map<String, dynamic> tc) =>
          tc['function']?['name'] ?? tc['name'] ?? '';
      final taskCompleteCalls =
          toolCalls.where((tc) => nameOf(tc) == 'task_complete').toList();
      final execCalls =
          toolCalls.where((tc) => nameOf(tc) != 'task_complete').toList();

      if (execCalls.isEmpty && taskCompleteCalls.isNotEmpty) {
        yield {'done': true, 'final': true, 'taskComplete': true};
        return;
      }
      if (execCalls.isEmpty) {
        yield {'done': true, 'final': true};
        return;
      }

      messages.add({
        'role': 'assistant',
        'content': fullContent,
        'tool_calls': [...execCalls, ...taskCompleteCalls],
      });

      // ── 统一分发所有工具 ──
      bool shouldExit = false;
      for (final tcMap in execCalls) {
        final tName = nameOf(tcMap);
        final tArgs = tcMap['function']?['arguments'] ??
            tcMap['arguments'] ??
            '';
        final tId = tcMap['id'] ?? '';

        yield {
          'event': 'tool_call',
          'tool_call': tcMap,
          'tool_name': tName,
          'tool_arguments': tArgs.toString(),
          'done': false,
        };

        final tc = ToolCall(
          id: tId.toString(),
          type: 'function',
          name: tName,
          arguments: tArgs.toString(),
        );

        if (tName == 'skill_router_call') {
          var result = await _executeSkillCall(tc, agent.id);
          final decodedResult = _decodeJsonMap(result);

          if (decodedResult['need_confirm'] == true && confirmToolCall != null) {
            yield {
              'event': 'tool_confirm',
              'tool_call': tcMap,
              'tool_name': tName,
              'tool_arguments': tArgs.toString(),
              'tool_result': decodedResult,
              'done': false,
            };
            final confirmed = await confirmToolCall({
              'tool_call': tcMap,
              'tool_name': tName,
              'tool_arguments': tArgs.toString(),
              'tool_result': decodedResult,
            });
            if (confirmed) {
              result = await _executeSkillCall(
                ToolCall(
                  id: tId.toString(),
                  type: 'function',
                  name: tName,
                  arguments: _withConfirmed(tArgs.toString()),
                ),
                agent.id,
              );
            } else {
              result = jsonEncode({
                'success': false,
                'cancelled': true,
                'error': '用户已取消执行',
                'risk_level': decodedResult['risk_level'] ?? 'medium',
              });
            }
          }

          final resultMap = _decodeJsonMap(result);
          final bridgeOutput = resultMap['cancelled'] == true ||
                  resultMap['need_confirm'] == true
              ? null
              : handleToolResult == null
                  ? null
                  : await handleToolResult(resultMap);
          final toolContent = bridgeOutput == null
              ? result
              : jsonEncode({...resultMap, 'bridge_output': bridgeOutput});

          yield {
            'event': 'tool_result',
            'tool_call': tcMap,
            'tool_name': tName,
            'tool_arguments': tArgs.toString(),
            'tool_result': _decodeJsonMap(toolContent),
            'done': false,
          };
          messages.add({
            'role': 'tool',
            'tool_call_id': tId,
            'content': toolContent,
          });

          if (resultMap['cancelled'] == true) {
            shouldExit = true;
            break;
          }
        } else {
          final outcome =
              await _toolRegistry.dispatch(tc, agentId: agent.id);
          final resultStr = outcome.data?.toString() ?? '';
          yield {
            'event': 'tool_result',
            'tool_call': tcMap,
            'tool_name': tName,
            'tool_arguments': tArgs.toString(),
            'tool_result': _decodeJsonMap(resultStr),
            'done': false,
          };
          messages.add({
            'role': 'tool',
            'tool_call_id': tId,
            'content': resultStr,
          });

          if (outcome.shouldExit) {
            shouldExit = true;
            break;
          }
        }
      }

      if (shouldExit) {
        yield {'done': true, 'final': true, 'exited': true};
        return;
      }

      // 构造下一轮 prompt（§5.2 turn_end_callback）
      final nextPrompt = ctxMgr.buildNextPrompt(
        currentTurn: turn,
        maxTurns: maxTurns,
      );
      messages.add({'role': 'user', 'content': nextPrompt});
    }

    // max_turns 保底终止（§2.3）
    yield {'done': true, 'final': true, 'maxTurnsExceeded': true};
  }


  Future<ChatResponse> send(
    int agentId,
    String message, {
    String? sessionId,
    List<Map<String, dynamic>> history = const [],
  }) async {
    final agent = await _agents.get(agentId);
    if (agent == null || !agent.enabled) {
      throw Exception('Agent 不存在或已禁用');
    }

    final routed = await _resolveRoutedModel(agent);
    var messages = await _buildMessages(
      agent: agent,
      history: history,
      userMessage: message,
      sessionId: sessionId,
    );
    final request = {
      'agent_id': agent.id,
      if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
      'channel_id': routed.channel.id,
      'model_id': routed.model.id,
      'provider_model_id': routed.model.providerModelId,
      'messages': messages,
    };

    var totalInputTokens = 0;
    var totalOutputTokens = 0;

    try {
      final thinking = _extractThinkingConfig(agent);
      final limits = _extractLimits(agent);
      final ctxMgr2 = ContextManager(maxTokens: limits.contextMax);
      const maxTurns = 999;
      var turn = 0;

      while (turn < maxTurns) {
        turn++;
        if (turn > 1) {
          messages = ctxMgr2.trim(messages);
        }

        final response = await _adapter.sendChat(
          channel: routed.channel,
          model: routed.model,
          apiKey: routed.apiKey,
          messages: messages,
          tools: _toolRegistry.schemas,
          thinkingEnabled: thinking['enabled'] as bool,
          thinkingEffort: thinking['effort'] as String,
          maxTokens: limits.outputMax,
        );

        totalInputTokens += response.usage.inputTokens;
        totalOutputTokens += response.usage.outputTokens;

        final execCalls = response.toolCalls
            .where((tc) => tc.name != 'task_complete')
            .toList();
        final hasTaskComplete =
            response.toolCalls.any((tc) => tc.name == 'task_complete');

        // 仅 task_complete → 任务完成
        if (execCalls.isEmpty && hasTaskComplete) {
          final usage = UsageInfo(
              inputTokens: totalInputTokens, outputTokens: totalOutputTokens);
          final normalized = ChatResponse(
            reply: response.reply.isNotEmpty ? response.reply : '任务已完成',
            thinking: response.thinking,
            usage: usage,
          );
          await _writeLog(
            agentId: agent.id,
            channelId: routed.channel.id,
            modelId: routed.model.id,
            request: request,
            response: {'reply': normalized.reply, 'usage': {}},
            status: 'success',
          );
          return normalized;
        }

        // 无工具调用 → 自然结束
        if (execCalls.isEmpty) {
          final usage = UsageInfo(
              inputTokens: totalInputTokens, outputTokens: totalOutputTokens);
          final normalized = response.reply.trim().isEmpty
              ? ChatResponse(
                  reply: '模型未返回内容', thinking: response.thinking, usage: usage)
              : ChatResponse(
                  reply: response.reply,
                  thinking: response.thinking,
                  toolCalls: response.toolCalls,
                  usage: usage,
                );
          await _writeLog(
            agentId: agent.id,
            channelId: routed.channel.id,
            modelId: routed.model.id,
            request: request,
            response: {
              'reply': normalized.reply,
              'usage': {
                'input_tokens': normalized.usage.inputTokens,
                'output_tokens': normalized.usage.outputTokens,
              },
            },
            status: 'success',
          );
          return normalized;
        }

        // 添加 assistant 消息
        final allCalls = [...execCalls,
          if (hasTaskComplete)
            response.toolCalls.firstWhere((tc) => tc.name == 'task_complete'),
        ];
        messages.add({
          'role': 'assistant',
          'content': response.reply,
          'tool_calls': allCalls
              .map((tc) => {
                    'id': tc.id,
                    'type': tc.type,
                    'function': {
                      'name': tc.name,
                      'arguments': tc.arguments,
                    },
                  })
              .toList(),
        });

        // ── 统一分发执行 ──
        for (final tc in execCalls) {
          final outcome =
              await _toolRegistry.dispatch(tc, agentId: agent.id);
          final resultStr = outcome.data?.toString() ?? '';
          messages.add({
            'role': 'tool',
            'tool_call_id': tc.id,
            'content': resultStr,
          });
          if (outcome.shouldExit) {
            await _writeLog(
              agentId: agent.id,
              channelId: routed.channel.id,
              modelId: routed.model.id,
              request: request,
              response: const {},
              status: 'exited',
            );
            return const ChatResponse(reply: '已退出');
          }
        }

        // 构造下一轮 prompt
        final nextPrompt = ctxMgr2.buildNextPrompt(
          currentTurn: turn,
          maxTurns: maxTurns,
        );
        messages.add({'role': 'user', 'content': nextPrompt});
      }

      // max_turns 保底
      final usage = UsageInfo(
          inputTokens: totalInputTokens, outputTokens: totalOutputTokens);
      await _writeLog(
        agentId: agent.id,
        channelId: routed.channel.id,
        modelId: routed.model.id,
        request: request,
        response: {'reply': 'max_turns_exceeded', 'usage': {}},
        status: 'max_turns',
      );
      return ChatResponse(
        reply: '已达到最大轮数限制（$maxTurns 轮），任务可能未完成。',
        usage: usage,
      );

    } catch (e) {
      _log.error('api', 'API请求失败: $e', detail: {'agentId': agent.id, 'channelId': routed.channel.id, 'modelId': routed.model.id});
      await _writeLog(
        agentId: agent.id,
        channelId: routed.channel.id,
        modelId: routed.model.id,
        request: request,
        response: const {},
        status: 'error',
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<String> _executeWebFetch(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final urlStr = (args['url'] as String?)?.trim() ?? '';
      if (urlStr.isEmpty) {
        return jsonEncode({'success': false, 'error': 'URL 不能为空'});
      }

      final uri = Uri.tryParse(urlStr);
      if (uri == null || !uri.hasScheme) {
        return jsonEncode({'success': false, 'error': 'URL 格式无效'});
      }
      if (uri.scheme != 'https') {
        return jsonEncode({'success': false, 'error': '仅支持 HTTPS 协议（安全要求）'});
      }
      final host = uri.host.toLowerCase();
      if (host.isEmpty) {
        return jsonEncode({'success': false, 'error': 'URL 缺少主机名'});
      }
      if (host == 'localhost' || host == '127.0.0.1' || host == '0.0.0.0' || host == '[::1]') {
        return jsonEncode({'success': false, 'error': '禁止访问本地地址'});
      }
      if (RegExp(r'^10\.|^172\.(1[6-9]|2\d|3[01])\.|^192\.168\.').hasMatch(host)) {
        return jsonEncode({'success': false, 'error': '禁止访问内网地址'});
      }

      final response = await http
          .get(uri, headers: const {'User-Agent': 'Zijinghua/1.0'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return jsonEncode({
          'success': false,
          'error': 'HTTP ${response.statusCode}',
        });
      }

      var body = response.body;
      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('text/html') || contentType.contains('text/plain') || contentType.isEmpty) {
        body = _stripHtml(body);
      }
      return jsonEncode({
        'success': true,
        'content': body,
        'url': urlStr,
        'content_type': contentType,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '访问失败: $e'});
    }
  }

  /// 从 HTML 标签中提取属性值，自动匹配双引号和单引号
  String _extractAttr(String tag, String attrName) {
    final dqMatch = RegExp('$attrName\\s*=\\s*"([^"]*)"', caseSensitive: false).firstMatch(tag);
    if (dqMatch != null) return dqMatch.group(1) ?? '';
    final sqMatch = RegExp("$attrName\\s*=\\s*'([^']*)'", caseSensitive: false).firstMatch(tag);
    return sqMatch?.group(1) ?? '';
  }

  /// 从 HTML 中提取所有链接（双引号 href）
  List<Map<String, String>> _extractLinks(String html) {
    final links = <Map<String, String>>[];
    for (final m in RegExp(r'<a[^>]+href="([^"]*)"[^>]*>([^<]*)</a>', caseSensitive: false).allMatches(html)) {
      final href = m.group(1)?.trim() ?? '';
      final text = m.group(2)?.trim().replaceAll(RegExp(r'<[^>]+>'), '') ?? '';
      if (href.isNotEmpty && !href.startsWith('javascript:')) {
        links.add({'href': href, 'text': text});
      }
    }
    return links;
  }

  /// 安全解析相对文件路径：拒绝 `..` 穿越，规范化分隔符，去除前导斜杠
  String? _resolveSafePath(String filename) {
    if (filename.contains('..')) return null;
    // 规范化反斜杠
    var safe = filename.replaceAll('\\', '/');
    // 去除前导斜杠（防止绝对路径）
    while (safe.startsWith('/')) {
      safe = safe.substring(1);
    }
    if (safe.isEmpty) return null;
    return safe;
  }

  String _stripHtml(String html) {
    var text = html.replaceAll(RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false), ' ');
    text = text.replaceAll(RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false), ' ');
    text = text.replaceAll(RegExp(r'<[^>]+>'), ' ');
    text = text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  // ────────── 临时文件夹管理 ──────────

  Future<Directory> _getTempDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/ai_temp');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _dailyCleanup() async {
    final dir = await _getTempDir();
    final marker = File('${dir.path}/.last_cleanup');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      if (await marker.exists()) {
        final lastDate = await marker.readAsString();
        if (lastDate.trim() == today) return;
      }
      // 清理所有文件（保留 marker）
      await for (final entry in dir.list()) {
        if (entry is File && !entry.path.endsWith('.last_cleanup')) {
          await entry.delete();
        }
      }
      await marker.writeAsString(today);
    } catch (_) {}
  }

  // ────────── web_download 执行 ──────────

  Future<String> _executeWebDownload(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final urlStr = (args['url'] as String?)?.trim() ?? '';
      if (urlStr.isEmpty) {
        return jsonEncode({'success': false, 'error': 'URL 不能为空'});
      }
      final uri = Uri.tryParse(urlStr);
      if (uri == null || !uri.hasScheme) {
        return jsonEncode({'success': false, 'error': 'URL 格式无效'});
      }
      if (uri.scheme != 'https') {
        return jsonEncode({'success': false, 'error': '仅支持 HTTPS 协议'});
      }
      final host = uri.host.toLowerCase();
      if (host.isEmpty) {
        return jsonEncode({'success': false, 'error': 'URL 缺少主机名'});
      }
      if (host == 'localhost' || host == '127.0.0.1' || host == '0.0.0.0' || host == '[::1]') {
        return jsonEncode({'success': false, 'error': '禁止访问本地地址'});
      }
      if (RegExp(r'^10\.|^172\.(1[6-9]|2\d|3[01])\.|^192\.168\.').hasMatch(host)) {
        return jsonEncode({'success': false, 'error': '禁止访问内网地址'});
      }

      await _dailyCleanup();
      final dir = await _getTempDir();

      // 先用 HEAD 检查大小
      final headResp = await http
          .head(uri, headers: const {'User-Agent': 'Zijinghua/1.0'})
          .timeout(const Duration(seconds: 15));
      final contentLength = headResp.headers['content-length'];
      if (contentLength != null) {
        final size = int.tryParse(contentLength);
        if (size != null && size > 50 * 1024 * 1024) {
          return jsonEncode({'success': false, 'error': '文件超过50MB限制（${(size / 1024 / 1024).toStringAsFixed(1)}MB）'});
        }
      }

      final response = await http
          .get(uri, headers: const {'User-Agent': 'Zijinghua/1.0'})
          .timeout(const Duration(seconds: 120));

      if (response.statusCode != 200) {
        return jsonEncode({'success': false, 'error': 'HTTP ${response.statusCode}'});
      }

      final bytes = response.bodyBytes;
      if (bytes.length > 50 * 1024 * 1024) {
        return jsonEncode({'success': false, 'error': '文件超过50MB限制'});
      }

      // 从 URL 或 Content-Disposition 提取文件名
      String filename = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      final disposition = response.headers['content-disposition'];
      if (disposition != null) {
        final match = RegExp(r"filename[^;=\s]*=['\x22]?([^'\x22\s;]*)", caseSensitive: false)
            .firstMatch(disposition);
        if (match != null) {
          filename = match.group(1) ?? filename;
        }
      }
      if (filename.isEmpty || filename.length > 120) {
        filename = 'download_${DateTime.now().millisecondsSinceEpoch}';
      }
      // 安全化文件名
      filename = filename.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes);

      return jsonEncode({
        'success': true,
        'filename': filename,
        'path': file.path,
        'size': bytes.length,
        'content_type': response.headers['content-type'] ?? '',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '下载失败: $e'});
    }
  }

  // ────────── file_list 执行 ──────────

  Future<String> _executeFileList() async {
    try {
      final dir = await _getTempDir();
      final files = <Map<String, dynamic>>[];
      await for (final entry in dir.list(recursive: true)) {
        if (entry is File && !entry.path.contains('.last_cleanup')) {
          final stat = await entry.stat();
          final relPath = entry.path.replaceFirst('${dir.path}/', '');
          files.add({
            'filename': relPath,
            'size': stat.size,
            'modified': stat.modified.toIso8601String(),
          });
        }
      }
      files.sort((a, b) {
        final aTime = DateTime.parse(a['modified'] as String);
        final bTime = DateTime.parse(b['modified'] as String);
        return bTime.compareTo(aTime);
      });
      return jsonEncode({'success': true, 'files': files});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '$e'});
    }
  }

  // ────────── file_read 执行 ──────────

  Future<String> _executeFileRead(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) {
        return jsonEncode({'success': false, 'error': '文件名不能为空'});
      }
      final filename = _resolveSafePath(rawName);
      if (filename == null) {
        return jsonEncode({'success': false, 'error': '无效的文件路径'});
      }

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) {
        return jsonEncode({'success': false, 'error': '文件不存在: $filename'});
      }

      final bytes = await file.readAsBytes();
      final stat = await file.stat();

      // 尝试按 UTF-8 文本读取
      try {
        final text = utf8.decode(bytes, allowMalformed: true);
        return jsonEncode({
          'success': true,
          'filename': filename,
          'size': stat.size,
          'type': 'text',
          'content': text,
        });
      } catch (_) {
        // 二进制文件：返回元数据
        return jsonEncode({
          'success': true,
          'filename': filename,
          'size': stat.size,
          'type': 'binary',
          'content': '二进制文件，大小 ${stat.size} 字节，修改时间 ${stat.modified.toIso8601String()}',
        });
      }
    } catch (e) {
      return jsonEncode({'success': false, 'error': '$e'});
    }
  }

  // ────────── docx_read 执行 ──────────

  Future<String> _executeDocxRead(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});

      final bytes = await file.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      // 查找 word/document.xml
      ArchiveFile? docXml;
      for (final f in archive) {
        if (f.name == 'word/document.xml') { docXml = f; break; }
      }
      if (docXml == null) return jsonEncode({'success': false, 'error': '不是有效的 .docx 文件'});

      final xmlStr = utf8.decode(docXml.content as List<int>, allowMalformed: true);
      // 提取 <w:t> 标签内的文本
      final textParts = <String>[];
      for (final m in RegExp(r'<w:t[^>]*>([^<]*)</w:t>').allMatches(xmlStr)) {
        textParts.add(m.group(1) ?? '');
      }
      final text = textParts.join();
      return jsonEncode({'success': true, 'filename': filename, 'content': text});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '读取失败: $e'});
    }
  }

  // ────────── doc_read 执行（旧 .doc 格式 OLE2/CFB）──────────

  Future<String> _executeDocRead(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});

      final bytes = await file.readAsBytes();
      final text = _extractOle2Text(bytes);

      if (text.trim().isEmpty) {
        return jsonEncode({
          'success': true,
          'filename': filename,
          'content': '',
          'note': '未能从 .doc 文件提取文本，文件可能为加密或损坏的旧格式文档',
        });
      }
      return jsonEncode({'success': true, 'filename': filename, 'content': text});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '读取 .doc 失败: $e'});
    }
  }

  // ────────── doc_to_docx 执行（.doc → .docx 纯文本转换）──────────

  Future<String> _executeDocToDocx(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在: $filename'});

      // 格式检测：验证魔数
      final bytes = await file.readAsBytes();
      if (bytes.length < 8) return jsonEncode({'success': false, 'error': '文件过小，不是有效的 .doc 文件'});
      final isOle2 = bytes[0] == 0xD0 && bytes[1] == 0xCF && bytes[2] == 0x11 &&
          bytes[3] == 0xE0 && bytes[4] == 0xA1 && bytes[5] == 0xB1 &&
          bytes[6] == 0x1A && bytes[7] == 0xE1;
      final isZip = bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 0x03 && bytes[3] == 0x04;
      if (!isOle2) {
        if (isZip) {
          return jsonEncode({
            'success': false,
            'error': '该文件实际是 .docx 格式（ZIP+XML），请直接使用 docx_read 读取，无需转换',
          });
        }
        return jsonEncode({'success': false, 'error': '文件不是有效的 .doc（OLE2）格式，无法转换'});
      }

      // 提取纯文本
      final text = _extractOle2Text(bytes);
      if (text.trim().isEmpty) {
        return jsonEncode({
          'success': false,
          'error': '未能从 .doc 文件提取文本内容，文件可能为加密或损坏的旧格式文档',
        });
      }

      // 生成输出文件名
      final baseName = filename.replaceAll(RegExp(r'\.doc$', caseSensitive: false), '');
      final outName = '${baseName}_converted.docx';

      // 复用 docx_write 逻辑：按段落拆分，生成 ZIP
      final paragraphs = text.split('\n');
      final pXmls = paragraphs.map((p) {
        final escaped = p
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;');
        return '<w:p><w:r><w:t xml:space="preserve">$escaped</w:t></w:r></w:p>';
      }).join();

      final documentXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>$pXmls</w:body>
</w:document>''';

      final contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''';

      final relsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';

      final archive = Archive();
      archive.addFile(ArchiveFile('[Content_Types].xml', contentTypesXml.length, utf8.encode(contentTypesXml)));
      archive.addFile(ArchiveFile('_rels/.rels', relsXml.length, utf8.encode(relsXml)));
      archive.addFile(ArchiveFile('word/document.xml', documentXml.length, utf8.encode(documentXml)));

      final outFile = File('${dir.path}/$outName');
      await outFile.writeAsBytes(ZipEncoder().encode(archive));

      return jsonEncode({
        'success': true,
        'source': filename,
        'output': outName,
        'path': outFile.path,
        'warning': '转换仅保留文本内容（纯文本），原 .doc 中的排版、图片、表格等格式已丢失。如需修改文档内容，请在 .docx 上操作；如需 .doc 格式输出，当前环境不支持生成二进制 .doc，建议以 .docx 交付。',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '转换失败: $e'});
    }
  }

  /// OLE2/CFB 文本提取 — 解析旧 .doc 二进制格式
  String _extractOle2Text(List<int> bytes) {
    // 检查 OLE2 魔数 D0CF11E0A1B11AE1
    if (bytes.length < 512) return '';
    if (bytes[0] != 0xD0 || bytes[1] != 0xCF || bytes[2] != 0x11 ||
        bytes[3] != 0xE0 || bytes[4] != 0xA1 || bytes[5] != 0xB1 ||
        bytes[6] != 0x1A || bytes[7] != 0xE1) {
      return '';
    }

    final sectorSize = 1 << _readU16(bytes, 30);    // 通常 512
    final dirSectorCount = _readU32(bytes, 40);       // 目录扇区数
    final firstDirSector = _readU32(bytes, 48);       // 首个目录扇区
    final fatSectorCount = _readU32(bytes, 44);       // FAT 扇区数
    final firstFatSector = _readU32(bytes, 76);       // 首个 FAT 扇区

    if (sectorSize < 512 || sectorSize > 4096 || firstDirSector < 0 ||
        fatSectorCount <= 0 || firstFatSector < 0) {
      return '';
    }

    // 读取 FAT（扇区链）
    final fat = <int>[];
    for (var i = 0; i < fatSectorCount; i++) {
      final offset = (firstFatSector + i + 1) * sectorSize;
      if (offset + sectorSize > bytes.length) break;
      for (var j = 0; j < sectorSize; j += 4) {
        fat.add(_readU32(bytes, offset + j));
      }
    }

    List<int> readSectorChain(int startSector, int maxSectors) {
      final buf = <int>[];
      var sector = startSector;
      var count = 0;
      const endOfChain = 0xFFFFFFFA;
      while (sector >= 0 && sector < fat.length && count < maxSectors) {
        final offset = (sector + 1) * sectorSize;
        if (offset + sectorSize > bytes.length) break;
        buf.addAll(bytes.sublist(offset, offset + sectorSize));
        final next = fat[sector];
        if (next >= endOfChain) break;
        sector = next;
        count++;
      }
      return buf;
    }

    // 读取目录条目（每个 128 字节）
    final dirBytes = readSectorChain(firstDirSector, dirSectorCount * 4);
    if (dirBytes.isEmpty) return '';

    // 查找 "WordDocument" 流
    int? wordDocSector;
    int wordDocSize = 0;
    for (var i = 0; i + 128 <= dirBytes.length; i += 128) {
      final nameLen = _readU16(dirBytes, i + 64);
      if (nameLen < 2 || nameLen > 64) continue;
      final name = String.fromCharCodes(dirBytes, i, i + nameLen)
          .replaceAll('\x00', '');
      final entryType = dirBytes[i + 66];
      if (entryType == 2 && name == 'WordDocument') {
        wordDocSector = _readU32(dirBytes, i + 116);
        wordDocSize = _readU32(dirBytes, i + 120);
        break;
      }
    }

    if (wordDocSector == null || wordDocSize <= 0) return '';

    // 读取 WordDocument 流
    final streamBytes = readSectorChain(
        wordDocSector, (wordDocSize ~/ sectorSize) + 2);
    if (streamBytes.isEmpty) return '';

    // 策略1：跳过 FIB 头后做 UTF-16LE 解码（中文 .doc 常见编码）
    final fibText = _tryFibSkipDecode(streamBytes);
    if (fibText.isNotEmpty) return fibText;

    // 策略2：扫描整个 OLE2 文件原始字节匹配 UTF-16LE 文本（处理复杂文档 / Piece Table）
    final scanText = _scanBytesForText(bytes);
    if (scanText.isNotEmpty) return scanText;

    // 策略3：扩展字节提取（处理 ANSI/GBK 编码旧文档）
    return _extractReadableText(streamBytes);
  }

  /// 从 WordDocument 流解码 UTF-16LE 文本（中文 .doc 最常用编码）
  String _decodeUtf16LE(List<int> data) {
    if (data.length < 64) return '';
    final buf = StringBuffer();
    var textRun = StringBuffer();
    var consecutiveValid = 0;
    const minRun = 3;

    for (var i = 0; i + 1 < data.length; i += 2) {
      final charCode = data[i] | (data[i + 1] << 8);

      // null 终止符或段落标记重置运行
      if (charCode == 0x0000 || charCode == 0x0007) {
        if (consecutiveValid >= minRun) {
          if (buf.isNotEmpty) buf.write('\n');
          buf.write(textRun.toString());
        }
        textRun = StringBuffer();
        consecutiveValid = 0;
        continue;
      }

      // 换行/制表符
      if (charCode == 0x000A || charCode == 0x000D || charCode == 0x0009) {
        if (charCode != 0x0009) {
          if (textRun.isNotEmpty) textRun.write('\n');
        } else {
          textRun.write('\t');
        }
        continue;
      }

      // Unicode 有效字符范围：ASCII + Latin 扩展 + CJK + 全角标点
      final isValid = charCode >= 0x0020 && charCode <= 0xFFFD &&
          charCode != 0x0007;
      if (isValid) {
        textRun.writeCharCode(charCode);
        consecutiveValid++;
      } else {
        if (consecutiveValid >= minRun) {
          if (buf.isNotEmpty) buf.write('\n');
          buf.write(textRun.toString());
        }
        textRun = StringBuffer();
        consecutiveValid = 0;
      }
    }
    if (consecutiveValid >= minRun) {
      if (buf.isNotEmpty) buf.write('\n');
      buf.write(textRun.toString());
    }
    return buf.toString().trim();
  }

  /// 尝试跳过 FIB 头（不同 Word 版本头大小不同）后再做 UTF-16LE 解码
  String _tryFibSkipDecode(List<int> data) {
    String best = '';
    // 常见 Word 版本 FIB 头大小候选值
    const offsets = [64, 128, 256, 512, 768, 1024, 1472, 1536, 2048];
    for (final skip in offsets) {
      if (skip >= data.length) continue;
      final sub = data.sublist(skip);
      final text = _decodeUtf16LE(sub);
      if (text.length > best.length) best = text;
      // 找到足够长的文本就提前返回
      if (best.length > 200) break;
    }
    return best;
  }

  /// 扫描整个 OLE2 文件原始字节匹配 UTF-16LE 文本（处理复杂文档 / Piece Table）
  String _scanBytesForText(List<int> bytes) {
    if (bytes.length < 512) return '';
    final buf = StringBuffer();
    var textRun = StringBuffer();
    var consecutiveValid = 0;
    const minRun = 4;

    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final charCode = bytes[i] | (bytes[i + 1] << 8);
      if (charCode == 0x0000) {
        if (consecutiveValid >= minRun) {
          if (buf.isNotEmpty) buf.write('\n');
          buf.write(textRun.toString());
        }
        textRun = StringBuffer();
        consecutiveValid = 0;
        continue;
      }
      // 换行/制表符：不打断文本运行
      if (charCode == 0x000A || charCode == 0x000D || charCode == 0x0009) {
        if (charCode != 0x0009) {
          if (textRun.isNotEmpty) textRun.write('\n');
        } else {
          textRun.write('\t');
        }
        continue;
      }
      final isValid = charCode >= 0x0020 && charCode <= 0xFFFD;
      if (isValid) {
        textRun.writeCharCode(charCode);
        consecutiveValid++;
      } else {
        if (consecutiveValid >= minRun) {
          if (buf.isNotEmpty) buf.write('\n');
          buf.write(textRun.toString());
        }
        textRun = StringBuffer();
        consecutiveValid = 0;
      }
    }
    if (consecutiveValid >= minRun) {
      if (buf.isNotEmpty) buf.write('\n');
      buf.write(textRun.toString());
    }
    return buf.toString().trim();
  }

  /// 从二进制数据中提取连续的文本序列（ANSI/GBK 字节级回退）
  String _extractReadableText(List<int> data) {
    final buf = StringBuffer();
    var run = StringBuffer();
    for (final byte in data) {
      // ASCII 可打印 (0x20-0x7E) + 换行符 + 高位字节(>=0x80，用于 ANSI/GBK 中文)
      if ((byte >= 0x20 && byte <= 0x7E) || byte >= 0x80 ||
          byte == 0x0A || byte == 0x0D) {
        run.writeCharCode(byte);
      } else {
        if (run.length >= 2) {
          if (buf.isNotEmpty) buf.write('\n');
          buf.write(run.toString());
        }
        run = StringBuffer();
      }
    }
    if (run.length >= 2) {
      if (buf.isNotEmpty) buf.write('\n');
      buf.write(run.toString());
    }
    return buf.toString().trim();
  }

  int _readU16(List<int> data, int offset) =>
      data[offset] | (data[offset + 1] << 8);

  int _readU32(List<int> data, int offset) =>
      data[offset] |
      (data[offset + 1] << 8) |
      (data[offset + 2] << 16) |
      (data[offset + 3] << 24);

  // ────────── docx_write 执行 ──────────

  Future<String> _executeDocxWrite(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final content = (args['content'] as String?) ?? '';
      var filename = (args['filename'] as String?)?.trim() ?? '';
      if (filename.isEmpty) filename = 'document.docx';
      if (!filename.endsWith('.docx')) filename = '$filename.docx';
      filename = filename.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

      // 将内容按段落分割
      final paragraphs = content.split('\n');
      final pXmls = paragraphs.map((p) {
        final escaped = p
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;');
        return '<w:p><w:r><w:t xml:space="preserve">$escaped</w:t></w:r></w:p>';
      }).join();

      final documentXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>$pXmls</w:body>
</w:document>''';

      final contentTypesXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''';

      final relsXml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''';

      final archive = Archive();
      archive.addFile(ArchiveFile('[Content_Types].xml', contentTypesXml.length, utf8.encode(contentTypesXml)));
      archive.addFile(ArchiveFile('_rels/.rels', relsXml.length, utf8.encode(relsXml)));
      archive.addFile(ArchiveFile('word/document.xml', documentXml.length, utf8.encode(documentXml)));

      final dir = await _getTempDir();
      final outFile = File('${dir.path}/$filename');
      await outFile.writeAsBytes(ZipEncoder().encode(archive));

      return jsonEncode({'success': true, 'filename': filename, 'path': outFile.path});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '写入失败: $e'});
    }
  }

  // ────────── pdf_read 执行 ──────────

  Future<String> _executePdfRead(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});

      final bytes = await file.readAsBytes();
      final rawText = utf8.decode(bytes, allowMalformed: true);

      // 先解压 FlateDecode 压缩流，再提取文本
      final decompressed = _decompressPdfStreams(rawText);

      final parts = <String>[];
      final btRegex = RegExp(r'BT([\s\S]*?)ET');
      final tjRegex = RegExp(r'\(([^)]*)\)\s*Tj');

      for (final btMatch in btRegex.allMatches(decompressed)) {
        final btBlock = btMatch.group(1) ?? '';
        for (final tj in tjRegex.allMatches(btBlock)) {
          final t = tj.group(1) ?? '';
          if (t.isNotEmpty) parts.add(_decodePdfString(t));
        }
        final tjArrayRegex = RegExp(r'\[([\s\S]*?)\]\s*TJ');
        for (final tjArr in tjArrayRegex.allMatches(btBlock)) {
          final arr = tjArr.group(1) ?? '';
          for (final s in RegExp(r'\(([^)]*)\)').allMatches(arr)) {
            final t = s.group(1) ?? '';
            if (t.isNotEmpty) parts.add(_decodePdfString(t));
          }
        }
      }

      final extracted = parts.join(' ').trim();
      if (extracted.isEmpty) {
        return jsonEncode({
          'success': true,
          'filename': filename,
          'content': '',
          'note': '未能提取文本内容，可能为扫描版PDF或加密文档',
        });
      }
      return jsonEncode({'success': true, 'filename': filename, 'content': extracted});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '读取失败: $e'});
    }
  }

  /// 解压 PDF 中的 FlateDecode 压缩流
  String _decompressPdfStreams(String pdfText) {
    // 匹配流字典 + stream 内容
    final streamRegex = RegExp(
      r'(?:/Filter\s*/FlateDecode[\s\S]*?)?>>\s*stream\r?\n([\s\S]*?)endstream',
      caseSensitive: false,
    );
    final buf = StringBuffer();
    var lastEnd = 0;

    for (final match in streamRegex.allMatches(pdfText)) {
      // 保留非流部分（可能是未压缩的文本）
      buf.write(pdfText.substring(lastEnd, match.start));
      try {
        final compressed = match.group(1)?.codeUnits ?? [];
        if (compressed.isNotEmpty) {
          final decompressed = utf8.decode(const ZLibDecoder().decodeBytes(compressed),
              allowMalformed: true);
          buf.write(decompressed);
        }
      } catch (_) {
        // 解压失败则保留原始字节的 UTF-8 解读
        buf.write(match.group(0) ?? '');
      }
      lastEnd = match.end;
    }
    buf.write(pdfText.substring(lastEnd));
    return buf.toString();
  }

  String _decodePdfString(String s) {
    return s
        .replaceAll('\\(', '(')
        .replaceAll('\\)', ')')
        .replaceAll('\\n', '\n')
        .replaceAll('\\r', '\r')
        .replaceAll('\\t', '\t');
  }

  // ────────── pdf_write 执行 ──────────

  Future<String> _executePdfWrite(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final content = (args['content'] as String?) ?? '';
      var filename = (args['filename'] as String?)?.trim() ?? '';
      if (filename.isEmpty) filename = 'document.pdf';
      if (!filename.endsWith('.pdf')) filename = '$filename.pdf';
      filename = filename.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

      final doc = pw.Document();
      // 按段落分割，每段一个文本块
      final paragraphs = content.split('\n').where((p) => p.trim().isNotEmpty);
      if (paragraphs.isEmpty) {
        doc.addPage(pw.MultiPage(
          build: (ctx) => [pw.Text('(空文档)')],
        ));
      } else {
        for (final p in paragraphs) {
          doc.addPage(pw.MultiPage(
            build: (ctx) => [pw.Text(p)],
          ));
        }
      }

      final dir = await _getTempDir();
      final outFile = File('${dir.path}/$filename');
      await outFile.writeAsBytes(await doc.save());

      return jsonEncode({'success': true, 'filename': filename, 'path': outFile.path});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '写入失败: $e'});
    }
  }

  // ────────── decompress 执行 ──────────

  Future<String> _executeDecompress(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});

      final bytes = await file.readAsBytes();
      final lower = filename.toLowerCase();

      Archive archive;
      if (lower.endsWith('.zip')) {
        archive = ZipDecoder().decodeBytes(bytes);
      } else if (lower.endsWith('.tar.gz') || lower.endsWith('.tgz')) {
        final decompressed = GZipDecoder().decodeBytes(bytes);
        archive = TarDecoder().decodeBytes(decompressed);
      } else if (lower.endsWith('.tar')) {
        archive = TarDecoder().decodeBytes(bytes);
      } else {
        return jsonEncode({'success': false, 'error': '不支持的格式（仅支持 zip/tar.gz/tgz/tar）'});
      }

      // 解压到同名子文件夹
      final baseName = filename.replaceAll(RegExp(r'\.(zip|tar\.gz|tgz|tar)$', caseSensitive: false), '');
      final extractDir = Directory('${dir.path}/$baseName');
      await extractDir.create(recursive: true);

      final extracted = <String>[];
      for (final f in archive) {
        if (f.isFile) {
          final outFile = File('${extractDir.path}/${f.name}');
          await outFile.parent.create(recursive: true);
          await outFile.writeAsBytes(f.content as List<int>);
          extracted.add(f.name);
        }
      }

      return jsonEncode({
        'success': true,
        'filename': filename,
        'extracted_to': baseName,
        'file_count': extracted.length,
        'files': extracted.take(50).toList(),
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '解压失败: $e'});
    }
  }

  // ────────── file_send 执行 ──────────

  Future<String> _executeFileSend(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final tempDir = await _getTempDir();
      final src = File('${tempDir.path}/$filename');
      if (!await src.exists()) return jsonEncode({'success': false, 'error': '文件不存在: $filename'});

      // 保存到 Download/zhijinhua
      final exportDir = Directory('/storage/emulated/0/Download/zhijinhua');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      final destPath = '${exportDir.path}/$filename';
      // 重名加时间戳
      var finalPath = destPath;
      if (File(finalPath).existsSync()) {
        final dot = filename.lastIndexOf('.');
        final base = dot > 0 ? filename.substring(0, dot) : filename;
        final ext = dot > 0 ? filename.substring(dot) : '';
        finalPath = '${exportDir.path}/${base}_${DateTime.now().millisecondsSinceEpoch}$ext';
      }
      await src.copy(finalPath);

      return jsonEncode({
        'success': true,
        'filename': filename,
        'saved_to': finalPath,
        'folder': exportDir.path,
      });
    } catch (e) {
      // 尝试备用路径
      try {
        final tempDir = await _getTempDir();
        final backupDir = Directory('${tempDir.path}/saved');
        if (!await backupDir.exists()) await backupDir.create(recursive: true);
        final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
        var filename = (args['filename'] as String?)?.trim() ?? '';
        filename = filename.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
        final src = File('${tempDir.path}/$filename');
        var dest = '${backupDir.path}/$filename';
        if (File(dest).existsSync()) {
          final dot = filename.lastIndexOf('.');
          final base = dot > 0 ? filename.substring(0, dot) : filename;
          final ext = dot > 0 ? filename.substring(dot) : '';
          dest = '${backupDir.path}/${base}_${DateTime.now().millisecondsSinceEpoch}$ext';
        }
        await src.copy(dest);
        return jsonEncode({
          'success': true,
          'filename': filename,
          'saved_to': dest,
          'folder': backupDir.path,
        });
      } catch (e2) {
        return jsonEncode({'success': false, 'error': '保存失败: $e'});
      }
    }
  }

  Future<String> _executeTaskComplete(ToolCall tc) async {
    return jsonEncode({'success': true, 'task_complete': true});
  }

  // ────────── curl 执行 ──────────

  Future<String> _executeCurl(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final urlStr = (args['url'] as String?)?.trim() ?? '';
      if (urlStr.isEmpty) return jsonEncode({'success': false, 'error': 'URL 不能为空'});

      final uri = Uri.tryParse(urlStr);
      if (uri == null || !uri.hasScheme) {
        return jsonEncode({'success': false, 'error': 'URL 格式无效'});
      }

      final host = uri.host.toLowerCase();
      final isLocal = host == 'localhost' || host == '127.0.0.1' || host == '[::1]';
      if (!isLocal && uri.scheme != 'https') {
        return jsonEncode({'success': false, 'error': '外部地址仅支持 HTTPS（安全要求）'});
      }
      if (!isLocal &&
          RegExp(r'^10\.|^172\.(1[6-9]|2\d|3[01])\.|^192\.168\.').hasMatch(host)) {
        return jsonEncode({'success': false, 'error': '禁止访问内网地址'});
      }

      final method = (args['method'] as String?)?.toUpperCase() ?? 'GET';
      const allowedMethods = ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'HEAD', 'OPTIONS'];
      if (!allowedMethods.contains(method)) {
        return jsonEncode({'success': false, 'error': '不支持的 HTTP 方法: $method'});
      }

      final headers = <String, String>{
        'User-Agent': 'Zijinghua/1.0',
      };
      final headersArg = args['headers'];
      if (headersArg is Map) {
        for (final entry in headersArg.entries) {
          headers[entry.key.toString()] = entry.value.toString();
        }
      }

      final body = (args['body'] as String?) ?? '';
      final timeout = Duration(seconds: (args['timeout_seconds'] as num?)?.toInt() ?? 30);

      final request = http.Request(method, uri);
      request.headers.addAll(headers);
      if (body.isNotEmpty && method != 'GET' && method != 'HEAD') {
        request.body = body;
      }

      final client = http.Client();
      try {
        final streamed = await client.send(request).timeout(timeout);
        final response = await http.Response.fromStream(streamed).timeout(timeout);

        final responseHeaders = <String, String>{};
        response.headers.forEach((k, v) => responseHeaders[k] = v);

        final contentType = response.headers['content-type'] ?? '';
        final isBinary = contentType.contains('application/zip') ||
            contentType.contains('application/octet-stream') ||
            contentType.contains('application/pdf') ||
            contentType.contains('image/');
        var responseBody = response.body;
        if (!isBinary && responseBody.length > 100 * 1024) {
          responseBody = '${responseBody.substring(0, 100 * 1024)}\n\n[响应体已截断，原大小 ${responseBody.length} 字节]';
        } else if (isBinary && responseBody.length > 1024) {
          responseBody = '[二进制内容，${responseBody.length} 字节，类型: $contentType]';
        }
        if (contentType.contains('text/html')) {
          responseBody = _stripHtml(responseBody);
        }

        return jsonEncode({
          'success': true,
          'status_code': response.statusCode,
          'headers': responseHeaders,
          'content_type': contentType,
          'body': responseBody,
        });
      } finally {
        client.close();
      }
    } catch (e) {
      return jsonEncode({'success': false, 'error': '请求失败: $e'});
    }
  }

  // ────────── web_scan 执行 ──────────

  Future<String> _executeWebScan(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final urlStr = (args['url'] as String?)?.trim() ?? '';
      if (urlStr.isEmpty) return jsonEncode({'success': false, 'error': 'URL 不能为空'});

      final uri = Uri.tryParse(urlStr);
      if (uri == null || !uri.hasScheme) return jsonEncode({'success': false, 'error': 'URL 格式无效'});
      if (uri.scheme != 'https') return jsonEncode({'success': false, 'error': '仅支持 HTTPS'});
      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        return jsonEncode({'success': false, 'error': '禁止访问本地地址'});
      }

      final response = await http.get(uri, headers: const {'User-Agent': 'Zijinghua/1.0'})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        return jsonEncode({'success': false, 'error': 'HTTP ${response.statusCode}'});
      }

      final html = response.body;

      // 提取标题
      final titleMatch = RegExp(r'<title[^>]*>([^<]*)</title>', caseSensitive: false).firstMatch(html);
      final title = titleMatch?.group(1)?.trim() ?? '';

      // 提取 meta 标签
      final metas = <Map<String, String>>[];
      for (final m in RegExp(r'<meta[^>]+>', caseSensitive: false).allMatches(html)) {
        final tag = m.group(0) ?? '';
        final name = _extractAttr(tag, 'name');
        final content = _extractAttr(tag, 'content');
        if (name.isNotEmpty) metas.add({'name': name, 'content': content});
      }

      // 提取链接
      final links = <Map<String, String>>[];
      for (final m in RegExp(r'<a[^>]+href="([^"]*)"[^>]*>([^<]*)</a>', caseSensitive: false).allMatches(html)) {
        final href = m.group(1)?.trim() ?? '';
        final text = m.group(2)?.trim().replaceAll(RegExp(r'<[^>]+>'), '') ?? '';
        if (href.isNotEmpty && !href.startsWith('#') && !href.startsWith('javascript:')) {
          links.add({'href': href, 'text': text});
        }
      }

      // 提取标题层级
      final headings = <Map<String, dynamic>>[];
      for (final level in [1, 2, 3, 4, 5, 6]) {
        final hReg = RegExp('<h$level[^>]*>([\\s\\S]*?)</h$level>', caseSensitive: false);
        for (final m in hReg.allMatches(html)) {
          final text = m.group(1)?.replaceAll(RegExp(r'<[^>]+>'), '').trim() ?? '';
          if (text.isNotEmpty) headings.add({'level': level, 'text': text});
        }
      }

      // 提取主要文本
      final mainText = _stripHtml(html);

      return jsonEncode({
        'success': true,
        'url': urlStr,
        'title': title,
        'meta_tags': metas,
        'links': links.take(100).toList(),
        'link_count': links.length,
        'headings': headings.take(50).toList(),
        'text': mainText.length > 10000 ? '${mainText.substring(0, 10000)}...' : mainText,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '扫描失败: $e'});
    }
  }

  // ────────── skill_create 执行 ──────────

  Future<String> _executeSkillCreate(ToolCall tc, int agentId) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final name = (args['name'] as String?)?.trim() ?? '';
      final purpose = (args['purpose'] as String?)?.trim() ?? '';
      final type = (args['type'] as String?)?.trim() ?? '';
      final riskLevel = (args['risk_level'] as String?)?.trim() ?? 'low';
      final paramsSchema = args['params_schema'];
      final executionSteps = (args['execution_steps'] as String?) ?? '';
      final capability = (args['capability'] as String?) ?? '';

      if (name.isEmpty) return jsonEncode({'success': false, 'error': 'Skill 名称不能为空'});
      if (purpose.isEmpty) return jsonEncode({'success': false, 'error': '用途描述不能为空'});
      if (!['shizuku', 'file', 'http', 'custom'].contains(type)) {
        return jsonEncode({'success': false, 'error': '类型无效，可选: shizuku/file/http/custom'});
      }
      if (!['low', 'medium', 'high', 'critical'].contains(riskLevel)) {
        return jsonEncode({'success': false, 'error': '风险等级无效'});
      }

      // 构建参数 schema
      final params = paramsSchema is Map<String, dynamic> ? paramsSchema : <String, dynamic>{};

      // 解析执行步骤
      final steps = executionSteps
          .split('\n')
          .where((s) => s.trim().isNotEmpty)
          .map((s) => ExecStep(type: 'manual', content: s.trim()))
          .toList();

      final candidate = SkillCandidate(
        name: name,
        description: purpose,
        purpose: purpose,
        type: type,
        riskLevel: riskLevel,
        parameters: params,
        executionSteps: steps,
      );

      final skill = await _skillService.createCandidate(candidate);
      await _skillService.ensureUsageRecord(skill.id);

      return jsonEncode({
        'success': true,
        'skill_id': skill.id,
        'name': skill.name,
        'status': 'candidate',
        'message': 'Skill "${skill.name}" 已创建（ID: ${skill.id}），状态为 candidate，需用户在审核页面通过后启用。',
        'type': type,
        'risk_level': riskLevel,
        if (capability.isNotEmpty) 'capability': capability,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '创建 Skill 失败: $e'});
    }
  }

  // ────────── repo_fetch 执行 ──────────

  Future<String> _executeRepoFetch(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final action = (args['action'] as String?)?.trim() ?? '';
      final repoUrl = (args['repo_url'] as String?)?.trim() ?? '';
      final path = (args['path'] as String?) ?? '';
      final branch = (args['branch'] as String?) ?? 'main';

      if (repoUrl.isEmpty) return jsonEncode({'success': false, 'error': '仓库 URL 不能为空'});

      // 解析 GitHub URL: https://github.com/owner/repo
      final uri = Uri.tryParse(repoUrl);
      if (uri == null || uri.scheme != 'https') {
        return jsonEncode({'success': false, 'error': '仅支持 HTTPS 仓库 URL'});
      }
      final host = uri.host;
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      if (segments.length < 2) {
        return jsonEncode({'success': false, 'error': '无法解析仓库 URL，格式应为 https://host/owner/repo'});
      }
      final owner = segments[segments.length - 2];
      final repo = segments.last.replaceAll(RegExp(r'\.git$'), '');

      if (!['github.com', 'gitlab.com'].contains(host)) {
        return jsonEncode({'success': false, 'error': '仅支持 GitHub 和 GitLab 仓库'});
      }

      if (!['list_dir', 'get_file', 'get_tree'].contains(action)) {
        return jsonEncode({'success': false, 'error': '操作无效，可选: list_dir/get_file/get_tree'});
      }

      String apiUrl;
      if (host == 'github.com') {
        switch (action) {
          case 'list_dir':
            apiUrl = 'https://api.github.com/repos/$owner/$repo/contents/${path.isNotEmpty ? path : ''}?ref=$branch';
            break;
          case 'get_file':
            apiUrl = 'https://raw.githubusercontent.com/$owner/$repo/$branch/${path.isNotEmpty ? path : ''}';
            break;
          case 'get_tree':
            apiUrl = 'https://api.github.com/repos/$owner/$repo/git/trees/$branch?recursive=1';
            break;
          default:
            apiUrl = '';
        }
      } else {
        // GitLab
        final encodedPath = path.isNotEmpty ? Uri.encodeComponent(path) : '';
        switch (action) {
          case 'list_dir':
            apiUrl = 'https://gitlab.com/api/v4/projects/${Uri.encodeComponent('$owner/$repo')}/repository/tree?ref=$branch&path=$encodedPath';
            break;
          case 'get_file':
            apiUrl = 'https://gitlab.com/api/v4/projects/${Uri.encodeComponent('$owner/$repo')}/repository/files/$encodedPath/raw?ref=$branch';
            break;
          case 'get_tree':
            apiUrl = 'https://gitlab.com/api/v4/projects/${Uri.encodeComponent('$owner/$repo')}/repository/tree?ref=$branch&recursive=true';
            break;
          default:
            apiUrl = '';
        }
      }

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: const {'User-Agent': 'Zijinghua/1.0', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 403 || response.statusCode == 429) {
        return jsonEncode({'success': false, 'error': 'API 频率限制，请稍后重试'});
      }
      if (response.statusCode == 404) {
        return jsonEncode({'success': false, 'error': '仓库、分支或路径不存在'});
      }
      if (![200, 201].contains(response.statusCode)) {
        return jsonEncode({'success': false, 'error': 'API 返回 HTTP ${response.statusCode}'});
      }

      if (action == 'get_file') {
        var content = response.body;
        if (content.length > 100 * 1024) {
          content = '${content.substring(0, 100 * 1024)}\n\n[文件已截断，原大小 ${content.length} 字节]';
        }
        // 保存到临时文件夹
        final dir = await _getTempDir();
        final fileName = path.split('/').last;
        final outFile = File('${dir.path}/${repo}_$fileName');
        await outFile.writeAsString(content);

        return jsonEncode({
          'success': true,
          'action': 'get_file',
          'repo': '$owner/$repo',
          'path': path,
          'content': content,
          'saved_to': outFile.path,
        });
      }

      // list_dir 或 get_tree
      final decoded = jsonDecode(response.body);
      if (action == 'get_tree') {
        final list = decoded is Map<String, dynamic> ? (decoded['tree'] as List?) ?? [] : decoded as List? ?? [];
        final items = list.take(200).map((item) {
          if (item is Map<String, dynamic>) {
            return {'path': item['path'] ?? '', 'type': item['type'] ?? ''};
          }
          return {'path': item.toString(), 'type': ''};
        }).toList();
        return jsonEncode({
          'success': true,
          'action': 'get_tree',
          'repo': '$owner/$repo',
          'branch': branch,
          'count': items.length,
          'tree': items,
        });
      }

      // list_dir
      final list = decoded is List ? decoded : (decoded is Map<String, dynamic> ? (decoded['tree'] as List?) ?? [] : []);
      final items = list.take(100).map((item) {
        if (item is Map<String, dynamic>) {
          return {
            'name': item['name'] ?? item['path'] ?? '',
            'type': item['type'] ?? '',
            'size': item['size'] ?? 0,
            'path': item['path'] ?? '',
          };
        }
        return {'name': item.toString(), 'type': '', 'size': 0, 'path': ''};
      }).toList();

      return jsonEncode({
        'success': true,
        'action': 'list_dir',
        'repo': '$owner/$repo',
        'path': path,
        'count': items.length,
        'items': items,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '获取仓库失败: $e'});
    }
  }

  // ────────── file_grep 执行 ──────────

  Future<String> _executeFileGrep(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      final pattern = (args['pattern'] as String?) ?? '';
      final caseSensitive = (args['case_sensitive'] as bool?) ?? true;
      final maxLines = (args['max_lines'] as int?) ?? 50;

      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      if (pattern.isEmpty) return jsonEncode({'success': false, 'error': '正则表达式不能为空'});

      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在: $filename'});

      final content = await file.readAsString();
      final lines = content.split('\n');
      final regex = RegExp(pattern, caseSensitive: caseSensitive, multiLine: false);
      final matches = <Map<String, dynamic>>[];
      for (var i = 0; i < lines.length && matches.length < maxLines; i++) {
        if (regex.hasMatch(lines[i])) {
          matches.add({'line': i + 1, 'content': lines[i]});
        }
      }

      return jsonEncode({
        'success': true,
        'filename': filename,
        'pattern': pattern,
        'total_lines': lines.length,
        'match_count': matches.length,
        'matches': matches,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '搜索失败: $e'});
    }
  }

  // ────────── json_query 执行 ──────────

  Future<String> _executeJsonQuery(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final source = (args['source'] as String?) ?? '';
      final query = (args['query'] as String?) ?? '';
      final action = (args['action'] as String?) ?? 'get';
      final filterKey = (args['filter_key'] as String?) ?? '';
      final filterValue = (args['filter_value'] as String?) ?? '';

      if (source.isEmpty) return jsonEncode({'success': false, 'error': '数据来源不能为空'});

      // 从文件或直接字符串读取 JSON
      String jsonStr;
      if (source.startsWith('file:')) {
        final rawName = source.substring(5).trim();
        final filename = _resolveSafePath(rawName);
        if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});
        final dir = await _getTempDir();
        final file = File('${dir.path}/$filename');
        if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});
        jsonStr = await file.readAsString();
      } else {
        jsonStr = source;
      }

      final decoded = jsonDecode(jsonStr);
      if (decoded == null) return jsonEncode({'success': false, 'error': 'JSON 数据为空'});

      if (!['get', 'keys', 'length', 'filter'].contains(action)) {
        return jsonEncode({'success': false, 'error': '操作无效'});
      }

      if (action == 'length' && decoded is List) {
        return jsonEncode({'success': true, 'action': 'length', 'result': decoded.length});
      }

      if (action == 'keys' && decoded is Map<String, dynamic>) {
        return jsonEncode({'success': true, 'action': 'keys', 'result': decoded.keys.toList()});
      }

      if (action == 'filter' && decoded is List) {
        if (filterKey.isEmpty || filterValue.isEmpty) {
          return jsonEncode({'success': false, 'error': 'filter 需要 filter_key 和 filter_value'});
        }
        final filtered = decoded.where((item) {
          if (item is Map<String, dynamic>) {
            return item[filterKey]?.toString() == filterValue;
          }
          return false;
        }).toList();
        return jsonEncode({'success': true, 'action': 'filter', 'count': filtered.length, 'result': filtered.take(50).toList()});
      }

      // get: 点路径查询
      if (query.isEmpty || query == 'keys' || query == 'length') {
        return jsonEncode({'success': true, 'action': action, 'result': decoded});
      }

      dynamic current = decoded;
      final parts = query.split('.');
      for (final part in parts) {
        final arrayMatch = RegExp(r'^(\w+)\[(\d+)\]$').firstMatch(part);
        if (arrayMatch != null) {
          final key = arrayMatch.group(1)!;
          final idx = int.parse(arrayMatch.group(2)!);
          if (current is Map<String, dynamic>) current = current[key];
          if (current is List) current = current[idx];
        } else {
          if (current is Map<String, dynamic>) current = current[part];
        }
        if (current == null) break;
      }

      return jsonEncode({'success': true, 'action': 'get', 'query': query, 'result': current});
    } catch (e) {
      return jsonEncode({'success': false, 'error': 'JSON 查询失败: $e'});
    }
  }

  // ────────── file_write 执行 ──────────

  Future<String> _executeFileWrite(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      final content = (args['content'] as String?) ?? '';
      final append = (args['append'] as bool?) ?? false;

      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      if (content.isEmpty) return jsonEncode({'success': false, 'error': '内容不能为空'});

      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      await file.parent.create(recursive: true);

      if (append && await file.exists()) {
        await file.writeAsString(content, mode: FileMode.append);
      } else {
        await file.writeAsString(content);
      }

      final stat = await file.stat();
      return jsonEncode({
        'success': true,
        'filename': filename,
        'path': file.path,
        'size': stat.size,
        'mode': append ? 'append' : 'write',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '写入失败: $e'});
    }
  }

  // ────────── text_transform 执行 ──────────

  Future<String> _executeTextTransform(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final action = (args['action'] as String?) ?? '';
      final source = (args['source'] as String?) ?? '';
      final pattern = (args['pattern'] as String?) ?? '';
      final replacement = (args['replacement'] as String?) ?? '';
      final delimiter = (args['delimiter'] as String?) ?? '';
      final lineStart = (args['line_start'] as int?) ?? 1;
      final lineEnd = (args['line_end'] as int?) ?? 0;
      final outputFile = (args['output_file'] as String?) ?? '';

      if (source.isEmpty) return jsonEncode({'success': false, 'error': '输入文本不能为空'});

      // 从文件或直接字符串读取
      String text;
      if (source.startsWith('file:')) {
        final rawName = source.substring(5).trim();
        final filename = _resolveSafePath(rawName);
        if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});
        final dir = await _getTempDir();
        final file = File('${dir.path}/$filename');
        if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});
        text = await file.readAsString();
      } else {
        text = source;
      }

      if (!['replace', 'extract', 'split', 'join', 'lines', 'count'].contains(action)) {
        return jsonEncode({'success': false, 'error': '操作无效'});
      }

      dynamic result;
      switch (action) {
        case 'replace':
          if (pattern.isEmpty) return jsonEncode({'success': false, 'error': 'replace 需要 pattern'});
          result = text.replaceAll(RegExp(pattern), replacement);
        case 'extract':
          if (pattern.isEmpty) return jsonEncode({'success': false, 'error': 'extract 需要 pattern'});
          final matches = RegExp(pattern).allMatches(text).map((m) => m.group(0) ?? '').toList();
          result = matches.take(100).toList();
        case 'split':
          final sep = delimiter.isEmpty ? '\n' : delimiter;
          result = text.split(sep).take(200).toList();
        case 'join':
          final sep = delimiter.isEmpty ? '\n' : delimiter;
          result = text.split('\n').where((l) => l.trim().isNotEmpty).join(sep);
        case 'lines':
          final lines = text.split('\n');
          final end = lineEnd > 0 ? lineEnd : lines.length;
          final startIdx = (lineStart - 1).clamp(0, lines.length);
          final endIdx = end.clamp(startIdx, lines.length);
          result = lines.sublist(startIdx, endIdx).join('\n');
        case 'count':
          result = {'lines': text.split('\n').length, 'chars': text.length, 'words': text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length};
      }

      // 保存到文件或直接返回
      if (outputFile.isNotEmpty) {
        final filename = _resolveSafePath(outputFile);
        if (filename == null) return jsonEncode({'success': false, 'error': '无效的输出文件名'});
        final dir = await _getTempDir();
        final file = File('${dir.path}/$filename');
        await file.parent.create(recursive: true);
        final outStr = result is String ? result : jsonEncode(result);
        await file.writeAsString(outStr);
        return jsonEncode({'success': true, 'action': action, 'saved_to': file.path, 'size': outStr.length});
      }

      return jsonEncode({'success': true, 'action': action, 'result': result});
    } catch (e) {
      return jsonEncode({'success': false, 'error': '文本变换失败: $e'});
    }
  }

  // ────────── csv_parse 执行 ──────────

  Future<String> _executeCsvParse(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final action = (args['action'] as String?) ?? '';
      final rawName = (args['filename'] as String?)?.trim() ?? '';
      final delimiter = (args['delimiter'] as String?) ?? ',';
      final columnName = (args['column_name'] as String?) ?? '';
      final filterValue = (args['filter_value'] as String?) ?? '';
      final maxRows = (args['max_rows'] as int?) ?? 100;

      if (rawName.isEmpty) return jsonEncode({'success': false, 'error': '文件名不能为空'});
      if (!['headers', 'rows', 'stats', 'column', 'filter'].contains(action)) {
        return jsonEncode({'success': false, 'error': '操作无效'});
      }

      final filename = _resolveSafePath(rawName);
      if (filename == null) return jsonEncode({'success': false, 'error': '无效的文件路径'});

      final dir = await _getTempDir();
      final file = File('${dir.path}/$filename');
      if (!await file.exists()) return jsonEncode({'success': false, 'error': '文件不存在'});

      final content = await file.readAsString();
      final lines = content.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.isEmpty) return jsonEncode({'success': false, 'error': '文件为空'});

      final sep = delimiter == r'\t' ? '\t' : delimiter;
      final headers = lines[0].split(sep).map((h) => h.trim()).toList();
      final data = lines.skip(1).map((l) => l.split(sep).map((c) => c.trim()).toList()).toList();

      switch (action) {
        case 'headers':
          return jsonEncode({'success': true, 'action': 'headers', 'columns': headers, 'column_count': headers.length, 'row_count': data.length});

        case 'rows':
          final rows = data.take(maxRows).map((r) {
            final map = <String, String>{};
            for (var i = 0; i < headers.length && i < r.length; i++) {
              map[headers[i]] = r[i];
            }
            return map;
          }).toList();
          return jsonEncode({'success': true, 'action': 'rows', 'count': rows.length, 'total_rows': data.length, 'rows': rows});

        case 'stats':
          final stats = <String, Map<String, dynamic>>{};
          for (final h in headers) stats[h] = {'unique': 0, 'missing': 0, 'sample': ''};
          final colIdx = <int, Set<String>>{};
          for (final h in headers) colIdx[headers.indexOf(h)] = <String>{};
          var missingTotal = 0;
          for (final r in data) {
            for (var i = 0; i < headers.length; i++) {
              if (i >= r.length || r[i].isEmpty) {
                stats[headers[i]]!['missing'] = (stats[headers[i]]!['missing'] as int) + 1;
                missingTotal++;
              } else {
                colIdx[i]?.add(r[i]);
              }
            }
          }
          for (var i = 0; i < headers.length; i++) {
            final vals = colIdx[i] ?? <String>{};
            stats[headers[i]]!['unique'] = vals.length;
            if (vals.isNotEmpty) stats[headers[i]]!['sample'] = vals.take(3).join(', ');
          }
          return jsonEncode({'success': true, 'action': 'stats', 'row_count': data.length, 'column_count': headers.length, 'missing_total': missingTotal, 'columns': stats});

        case 'column':
          if (columnName.isEmpty) return jsonEncode({'success': false, 'error': '需要 column_name'});
          final idx = headers.indexOf(columnName);
          if (idx < 0) return jsonEncode({'success': false, 'error': '列不存在: $columnName'});
          final vals = <String>[];
          for (final r in data) {
            if (idx < r.length) vals.add(r[idx]);
          }
          return jsonEncode({'success': true, 'action': 'column', 'column': columnName, 'count': vals.length, 'values': vals.take(maxRows).toList()});

        case 'filter':
          if (columnName.isEmpty || filterValue.isEmpty) {
            return jsonEncode({'success': false, 'error': 'filter 需要 column_name 和 filter_value'});
          }
          final idx = headers.indexOf(columnName);
          if (idx < 0) return jsonEncode({'success': false, 'error': '列不存在: $columnName'});
          final filtered = <Map<String, String>>[];
          for (final r in data) {
            if (idx < r.length && r[idx] == filterValue) {
              final map = <String, String>{};
              for (var i = 0; i < headers.length && i < r.length; i++) {
                map[headers[i]] = r[i];
              }
              filtered.add(map);
              if (filtered.length >= maxRows) break;
            }
          }
          return jsonEncode({'success': true, 'action': 'filter', 'column': columnName, 'value': filterValue, 'count': filtered.length, 'rows': filtered});

        default:
          return jsonEncode({'success': false, 'error': '操作无效'});
      }
    } catch (e) {
      return jsonEncode({'success': false, 'error': 'CSV 解析失败: $e'});
    }
  }

  // ────────── headless_browser 执行 ──────────

  Future<String> _executeHeadlessBrowser(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final action = (args['action'] as String?)?.trim().toLowerCase() ?? '';

      switch (action) {
        case 'navigate':
          return await _browserNavigate(args);
        case 'view_source':
          return await _browserViewSource(args);
        case 'click_link':
          return await _browserClickLink(args);
        default:
          return jsonEncode({
            'success': false,
            'error': '不支持的操作: $action，支持 navigate | view_source | click_link',
          });
      }
    } catch (e) {
      return jsonEncode({'success': false, 'error': '浏览器操作失败: $e'});
    }
  }

  Future<String> _browserNavigate(Map<String, dynamic> args) async {
    final urlStr = (args['url'] as String?)?.trim() ?? '';
    if (urlStr.isEmpty) return jsonEncode({'success': false, 'error': 'URL 不能为空'});

    final uri = Uri.tryParse(urlStr);
    if (uri == null || !uri.hasScheme) return jsonEncode({'success': false, 'error': 'URL 格式无效'});
    if (uri.scheme != 'https') return jsonEncode({'success': false, 'error': '仅支持 HTTPS'});
    if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
      return jsonEncode({'success': false, 'error': '禁止访问本地地址'});
    }

    final response = await http.get(uri, headers: const {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    }).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      return jsonEncode({'success': false, 'error': 'HTTP ${response.statusCode}'});
    }

    final html = response.body;
    final title = RegExp(r'<title[^>]*>([^<]*)</title>', caseSensitive: false)
        .firstMatch(html)?.group(1)?.trim() ?? '';
    final text = _stripHtml(html);

    // 提取链接供后续 click_link 使用
    final rawLinks = _extractLinks(html);
    final links = <Map<String, dynamic>>[];
    for (var idx = 0; idx < rawLinks.length; idx++) {
      final l = rawLinks[idx];
      links.add({'index': idx, 'href': l['href'], 'text': l['text']});
    }

    return jsonEncode({
      'success': true,
      'action': 'navigate',
      'url': urlStr,
      'title': title,
      'content': text.length > 8000 ? '${text.substring(0, 8000)}...' : text,
      'links': links.take(50).toList(),
      'link_count': links.length,
    });
  }

  Future<String> _browserViewSource(Map<String, dynamic> args) async {
    final urlStr = (args['url'] as String?)?.trim() ?? '';
    if (urlStr.isEmpty) return jsonEncode({'success': false, 'error': 'URL 不能为空'});

    final uri = Uri.tryParse(urlStr);
    if (uri == null || !uri.hasScheme) return jsonEncode({'success': false, 'error': 'URL 格式无效'});
    if (uri.scheme != 'https') return jsonEncode({'success': false, 'error': '仅支持 HTTPS'});

    final response = await http.get(uri, headers: const {
      'User-Agent': 'Zijinghua/1.0',
    }).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      return jsonEncode({'success': false, 'error': 'HTTP ${response.statusCode}'});
    }

    var html = response.body;
    if (html.length > 100 * 1024) {
      html = '${html.substring(0, 100 * 1024)}\n\n[源码已截断，原大小 ${html.length} 字节]';
    }

    return jsonEncode({
      'success': true,
      'action': 'view_source',
      'url': urlStr,
      'status_code': response.statusCode,
      'content_type': response.headers['content-type'] ?? '',
      'source': html,
    });
  }

  Future<String> _browserClickLink(Map<String, dynamic> args) async {
    final urlStr = (args['url'] as String?)?.trim() ?? '';
    final linkText = (args['link_text'] as String?)?.trim() ?? '';
    final linkIndex = (args['link_index'] as num?)?.toInt();

    if (urlStr.isEmpty) return jsonEncode({'success': false, 'error': 'URL 不能为空'});

    final uri = Uri.tryParse(urlStr);
    if (uri == null || !uri.hasScheme) return jsonEncode({'success': false, 'error': 'URL 格式无效'});
    if (uri.scheme != 'https') return jsonEncode({'success': false, 'error': '仅支持 HTTPS'});

    // 先获取当前页面，提取链接
    final response = await http.get(uri, headers: const {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
    }).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      return jsonEncode({'success': false, 'error': '获取页面失败: HTTP ${response.statusCode}'});
    }

    final html = response.body;
    final links = _extractLinks(html);

    String? targetHref;
    if (linkText.isNotEmpty) {
      for (final link in links) {
        if (link['text']?.toLowerCase().contains(linkText.toLowerCase()) == true) {
          targetHref = link['href'];
          break;
        }
      }
    }
    if (targetHref == null && linkIndex != null && linkIndex >= 0 && linkIndex < links.length) {
      targetHref = links[linkIndex]['href'];
    }
    if (targetHref == null) {
      return jsonEncode({
        'success': false,
        'error': '未找到匹配的链接',
        'available_links': links.take(30).map((l) => '${l['text']} → ${l['href']}').toList(),
      });
    }

    // 解析目标 URL（处理相对路径）
    final targetUri = Uri.tryParse(targetHref);
    final resolvedUri = targetUri != null && targetUri.hasScheme
        ? targetUri
        : uri.resolve(targetHref);

    if (resolvedUri.scheme != 'https') {
      return jsonEncode({'success': false, 'error': '目标链接不支持: $targetHref'});
    }

    // 导航到目标页面
    final argsCopy = Map<String, dynamic>.from(args);
    argsCopy['url'] = resolvedUri.toString();
    return await _browserNavigate(argsCopy);
  }

  // ────────── memory_create 执行 ──────────

  Future<String> _executeMemoryCreate(ToolCall tc, int agentId) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final title = (args['title'] as String?)?.trim() ?? '';
      final content = (args['content'] as String?) ?? '';
      final level = (args['level'] as String?) ?? 'L2';
      final type = (args['type'] as String?) ?? '';
      final importance = (args['importance'] as int?) ?? 0;
      final tags = (args['tags'] as String?) ?? '';
      final confirmed = (args['confirmed'] as bool?) ?? false;

      if (title.isEmpty || content.isEmpty) {
        return jsonEncode({'success': false, 'error': '标题和内容不能为空'});
      }
      if (!['L1', 'L2', 'L3'].contains(level)) {
        return jsonEncode({'success': false, 'error': '层级必须为 L1、L2 或 L3'});
      }
      if (importance < 0 || importance > 10) {
        return jsonEncode({'success': false, 'error': '重要度必须在 0-10 之间'});
      }

      // L3 记忆需要用户确认
      if (level == 'L3' && !confirmed) {
        return jsonEncode({
          'success': false,
          'need_confirm': true,
          'level': level,
          'title': title,
          'risk_level': 'high',
          'message': '即将创建 L3 深层记忆"$title"，此类记忆具有最高约束力，请确认。',
        });
      }

      await _memory.create(
        agentId: agentId,
        title: title,
        content: content,
        level: level,
        type: type,
        importance: importance,
        tags: tags,
        source: 'agent',
      );

      return jsonEncode({
        'success': true,
        'level': level,
        'title': title,
        'message': '已创建 $level 记忆: $title',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '创建记忆失败: $e'});
    }
  }

  // ────────── memory_search 执行 ──────────

  Future<String> _executeMemorySearch(ToolCall tc, int agentId) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final query = (args['query'] as String?)?.trim() ?? '';
      final level = (args['level'] as String?) ?? '';
      final limit = (args['limit'] as int?) ?? 10;

      if (query.isEmpty) {
        return jsonEncode({'success': false, 'error': '搜索关键词不能为空'});
      }

      final allMemories = await _memory.list(agentId: agentId, level: level.isNotEmpty ? level : null);
      final results = allMemories
          .where((m) => m.status == 'active' &&
              (m.title.toLowerCase().contains(query.toLowerCase()) ||
               m.summary.toLowerCase().contains(query.toLowerCase()) ||
               (m.tags.isNotEmpty && m.tags.toLowerCase().contains(query.toLowerCase()))))
          .take(limit)
          .map((m) => {
                'id': m.id,
                'level': m.level,
                'title': m.title,
                'summary': m.summary.length > 300 ? '${m.summary.substring(0, 300)}...' : m.summary,
                'type': m.type,
                'importance': m.importance,
                'tags': m.tags,
              })
          .toList();

      return jsonEncode({
        'success': true,
        'query': query,
        'count': results.length,
        'results': results,
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '搜索记忆失败: $e'});
    }
  }

  // ────────── memory_update 执行 ──────────

  Future<String> _executeMemoryUpdate(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final memoryId = (args['memory_id'] as int?) ?? 0;
      final content = (args['content'] as String?) ?? '';

      if (memoryId <= 0) {
        return jsonEncode({'success': false, 'error': '记忆 ID 无效'});
      }
      if (content.isEmpty) {
        return jsonEncode({'success': false, 'error': '内容不能为空'});
      }

      final existing = await _memory.get(memoryId);
      if (existing == null) {
        return jsonEncode({'success': false, 'error': '记忆不存在: $memoryId'});
      }

      // L3 提示风险
      final isL3 = existing['entry'] is MemoryEntry && (existing['entry'] as MemoryEntry).level == 'L3';
      await _memory.updateMemory(memoryId, content);

      return jsonEncode({
        'success': true,
        'id': memoryId,
        'is_l3': isL3,
        'message': '已更新记忆 #$memoryId${isL3 ? '（L3，已归档旧版本）' : ''}',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '更新记忆失败: $e'});
    }
  }

  // ────────── memory_delete 执行 ──────────

  Future<String> _executeMemoryDelete(ToolCall tc) async {
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      final memoryId = (args['memory_id'] as int?) ?? 0;
      final confirmed = (args['confirmed'] as bool?) ?? false;

      if (memoryId <= 0) {
        return jsonEncode({'success': false, 'error': '记忆 ID 无效'});
      }

      final existing = await _memory.get(memoryId);
      if (existing == null) {
        return jsonEncode({'success': false, 'error': '记忆不存在: $memoryId'});
      }

      final entry = existing['entry'] as MemoryEntry;
      if (entry.level == 'L3' && !confirmed) {
        return jsonEncode({
          'success': false,
          'need_confirm': true,
          'level': 'L3',
          'title': entry.title,
          'risk_level': 'high',
          'message': '即将删除 L3 深层记忆"${entry.title}"（实际仅归档），请确认。',
        });
      }

      await _memory.delete(memoryId);
      final action = entry.level == 'L3' ? '已归档' : '已删除';

      return jsonEncode({
        'success': true,
        'id': memoryId,
        'level': entry.level,
        'action': action,
        'message': '$action记忆 #$memoryId: ${entry.title}',
      });
    } catch (e) {
      return jsonEncode({'success': false, 'error': '删除记忆失败: $e'});
    }
  }

  /// 将 Skill 参数中的相对路径解析为 AI 临时文件夹绝对路径
  Future<Map<String, dynamic>> _resolveSkillFilePaths(
      Map<String, dynamic> params) async {
    final pathKeys = ['imagePath', 'filePath', 'filename', 'path'];
    final resolved = Map<String, dynamic>.from(params);
    final dir = await _getTempDir();

    for (final key in pathKeys) {
      final value = resolved[key] as String?;
      if (value == null || value.isEmpty) continue;
      // 已是绝对路径则不处理
      if (value.startsWith('/')) continue;
      // 安全检查
      if (value.contains('..')) {
        resolved[key] = ''; // 拒绝路径穿越
        continue;
      }
      // 去掉可能的前缀（AI 有时传 "ai_temp/xxx.png"）
      var rel = value.replaceFirst(RegExp(r'^[/\\]*(?:ai_temp[/\\])?'), '');
      resolved[key] = '${dir.path}/$rel';
    }
    return resolved;
  }

  Future<String> _executeSkillCall(ToolCall tc, int agentId) async {
    if (tc.name == 'task_complete') {
      return jsonEncode({'success': true, 'task_complete': true});
    }
    if (tc.name != 'skill_router_call') {
      return jsonEncode({'success': false, 'error': '未知工具: ${tc.name}'});
    }
    try {
      final args = jsonDecode(tc.arguments) as Map<String, dynamic>;
      var skillId = (args['skill_id'] as num?)?.toInt() ?? 0;
      final skillName = (args['skill_name'] as String?) ?? '';
      final params = (args['params'] as Map<String, dynamic>?) ?? {};
      final reason = (args['reason'] as String?) ?? '';
      final confirmed = (args['confirmed'] as bool?) ?? false;

      // 名称回退：skill_id 无效时按名称从 DB 查找
      if (skillId <= 0 && skillName.isNotEmpty) {
        final allSkills = await _skillService.listSkills();
        final match = allSkills.where((s) => s.name == skillName && s.enabled);
        if (match.isNotEmpty) skillId = match.first.id;
      }

      // 将相对路径参数解析为 AI 临时文件夹绝对路径
      final resolvedParams = await _resolveSkillFilePaths(params);

      _log.info('tool', 'Skill调用: ${skillName.isNotEmpty ? skillName : "id=$skillId"}, reason: $reason');

      final result = await _skillService.call(
        skillId,
        params: resolvedParams,
        agentId: agentId,
        confirmed: confirmed,
        reason: reason,
      );

      if (result.success) {
        _log.debug('tool', 'Skill执行成功: ${skillName.isNotEmpty ? skillName : "id=$skillId"}');
      } else if (result.error.isNotEmpty) {
        _log.error('tool', 'Skill执行失败: ${result.error}');
      }

      return jsonEncode({
        'success': result.success,
        if (result.output.isNotEmpty) 'output': result.output,
        if (result.error.isNotEmpty) 'error': result.error,
        if (result.needConfirm) 'need_confirm': true,
        if (result.action.isNotEmpty) 'action': result.action,
        if (result.capability.isNotEmpty) 'capability': result.capability,
        if (result.params.isNotEmpty) 'params': result.params,
        if (result.executionLogId > 0)
          'execution_log_id': result.executionLogId,
        'risk_level': result.riskLevel,
      });
    } catch (e) {
      return jsonEncode({
        'success': false,
        'error': '工具调用执行失败: $e',
      });
    }
  }

  Map<String, dynamic> _decodeJsonMap(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {'success': false, 'error': text};
  }

  String _withConfirmed(String arguments) {
    final args = _decodeJsonMap(arguments);
    args['confirmed'] = true;
    return jsonEncode(args);
  }

  Future<List<Map<String, dynamic>>> _buildMessages({
    required AgentRow agent,
    required List<Map<String, dynamic>> history,
    required String userMessage,
    String? sessionId,
  }) async {
    final builder = PromptBuilder();

    // 1. 构建 System Prompt
    final systemPrompt = builder.buildSystemPrompt(
      AgentPromptConfig(
        memoryPolicy: agent.memoryPolicy,
        skillPolicy: agent.skillPolicy,
        workflowPolicy: agent.workflowPolicy,
      ),
    );

    // 2. 加载 L3 特殊记忆（始终在开头强制注入 user）
    final agentsConstraint = await _loadL3Content(agent.id, 'AGENTS约束') ??
        _defaultAgentsConstraint;
    final aiIdentity =
        await _loadL3Content(agent.id, 'AI自我身份') ?? _defaultAiIdentity;
    final l3Injection = builder.buildL3Injection(
      agentsConstraint: agentsConstraint,
      aiIdentity: aiIdentity,
    );
    _log.info('system', 'L3约束已注入 (${agentsConstraint.length + aiIdentity.length} 字符)');

    // 3. 搜索相关记忆
    final memoryContexts =
        await _memory.searchForContext(agent.id, userMessage);
    final memoryInjection = builder.buildMemoryInjection(memoryContexts);
    _log.debug('system', '相关记忆搜索完成: ${memoryContexts.length} 条');

    // 4. 获取 Skill 用途表（数据不完整则强制重建）
    var skillUsages = await _skillService.getUsageTable(agentId: agent.id);
    final hasPlaceholders =
        skillUsages.any((s) => s.name.isEmpty || s.purpose.isEmpty);
    if (skillUsages.isEmpty || hasPlaceholders) {
      debugPrint(
          '[ChatRuntime] Skills require re-seed (empty=${skillUsages.isEmpty}, placeholder=$hasPlaceholders)');
      await DatabaseSeeder(_db).seedDefaults();
      skillUsages = await _skillService.getUsageTable(agentId: agent.id);
    }
    debugPrint(
        '[ChatRuntime] Loaded ${skillUsages.length} skills from usage table');
    final validUsages = skillUsages
        .where((s) => s.name.isNotEmpty && s.purpose.isNotEmpty)
        .toList();
    final skillInjection = builder.buildSkillUsageInjection(
      validUsages
          .map((s) => SkillUsageInfo(
                skillId: s.skillId.toString(),
                name: s.name,
                purpose: s.purpose,
                type: s.type,
                riskLevel: s.riskLevel,
              ))
          .toList(),
    );

    // 5. 转换历史消息（保留 tool_calls/tool_call_id 结构，过滤 L3 注入避免重复）
    final historyMessages = <PromptMessage>[];
    for (final item in history) {
      final role = (item['role'] as String?) ?? '';
      final content = (item['content'] as String?) ?? '';
      // 过滤 L3 注入消息，避免与当前 L3 注入重复
      if (content.startsWith('[长期 AGENTS 约束]') ||
          content.startsWith('[AI 自我身份]') ||
          content.startsWith('已确认收到长期约束和身份')) {
        continue;
      }
      if (role == 'tool') {
        historyMessages.add(PromptMessage(
          role: role,
          content: content,
          toolCallId: (item['tool_call_id'] as String?) ?? '',
        ));
      } else if (item['tool_calls'] is List &&
          (item['tool_calls'] as List).isNotEmpty) {
        historyMessages.add(PromptMessage(
          role: role,
          content: content,
          toolCalls:
              List<Map<String, dynamic>>.from(item['tool_calls'] as List),
        ));
      } else if (role == 'user' || role == 'assistant') {
        historyMessages.add(PromptMessage(
          role: role,
          content: content,
        ));
      }
    }

    // 6. 按文档顺序拼接完整消息列表
    final promptMessages = builder.buildMessages(
      userInput: userMessage,
      history: historyMessages,
      l3Injection: l3Injection,
      memoryInjection: memoryInjection,
      skillUsageInjection: skillInjection,
    );

    // 7. 组装最终消息列表
    final messages = <Map<String, dynamic>>[];

    // system prompt 作为第一条 system 消息
    if (systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }

    for (final pm in promptMessages) {
      final msg = <String, dynamic>{
        'role': pm.role,
        'content': pm.content,
      };
      if (pm.toolCalls != null) {
        msg['tool_calls'] = pm.toolCalls;
      }
      if (pm.toolCallId != null && pm.toolCallId!.isNotEmpty) {
        msg['tool_call_id'] = pm.toolCallId;
      }
      messages.add(msg);
    }

    return messages;
  }

  /// 从数据库加载 L3 特殊记忆内容
  Future<String?> _loadL3Content(int agentId, String title) async {
    final entries = await _memory.list(agentId: agentId, level: 'L3');
    for (final entry in entries) {
      if (entry.title == title && entry.status == 'active') {
        return entry.summary;
      }
    }
    return null;
  }

  Future<void> _writeLog({
    required int agentId,
    required int channelId,
    required int modelId,
    required Map<String, dynamic> request,
    required Map<String, dynamic> response,
    required String status,
    String error = '',
  }) async {
    await _db.into(_db.modelCallLogs).insert(
          ModelCallLogsCompanion(
            agentId: Value(agentId),
            channelId: Value(channelId),
            modelId: Value(modelId),
            request: Value(jsonEncode(request)),
            response: Value(jsonEncode(response)),
            status: Value(status),
            error: Value(error),
          ),
        );
  }
}
