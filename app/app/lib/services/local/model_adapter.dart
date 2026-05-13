import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../database/app_database.dart';
import '../../models/chat.dart';

class ModelAdapterResult {
  final bool success;
  final String message;

  const ModelAdapterResult({required this.success, required this.message});
}

class ModelAdapter {
  final http.Client _client;

  ModelAdapter({http.Client? client}) : _client = client ?? http.Client();

  Future<ModelAdapterResult> testGeneration({
    required ModelChannelRow channel,
    required String apiKey,
    String? model,
  }) async {
    final modelId = model ?? 'test';
    final response = switch (channel.type) {
      'anthropic' => await _postAnthropicMessage(channel, apiKey, modelId),
      'openai_responses' => await _postOpenAIResponse(channel, apiKey, modelId),
      _ => await _postOpenAIChat(channel, apiKey, modelId),
    };

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return ModelAdapterResult(
        success: false,
        message: _responseMessage(response),
      );
    }

    // 检查 AI 回复内容
    final reply = _extractTestReply(response.body, channel.type);
    if (reply.trim().isEmpty) {
      return const ModelAdapterResult(
        success: false,
        message: 'AI 返回空内容，测试失败',
      );
    }

    return ModelAdapterResult(
      success: true,
      message: '测试成功 — AI 回复: "${reply.length > 80 ? '${reply.substring(0, 80)}...' : reply}"',
    );
  }

  /// 从测试响应中提取 AI 文本回复
  String _extractTestReply(String body, String type) {
    try {
      final parsed = jsonDecode(body) as Map<String, dynamic>;
      switch (type) {
        case 'anthropic':
          final content = parsed['content'] as List?;
          if (content != null && content.isNotEmpty) {
            return (content[0] as Map<String, dynamic>)['text']?.toString() ?? '';
          }
        case 'openai_responses':
          final output = parsed['output'] as List?;
          if (output != null && output.isNotEmpty) {
            final first = output[0] as Map<String, dynamic>;
            final contentList = first['content'] as List?;
            if (contentList != null && contentList.isNotEmpty) {
              return (contentList[0] as Map<String, dynamic>)['text']?.toString() ?? '';
            }
          }
        default: // openai_chat / openai_compatible
          final choices = parsed['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            return (choices[0] as Map<String, dynamic>)['message']?['content']?.toString() ?? '';
          }
      }
    } catch (_) {}
    return '';
  }

  Future<ChatResponse> sendChat({
    required ModelChannelRow channel,
    required ModelCatalogRow model,
    required String apiKey,
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) async {
    final response = switch (channel.type) {
      'anthropic' =>
        await _sendAnthropicChat(channel, model, apiKey, messages, tools: tools,
            thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens),
      'openai_responses' =>
        await _sendOpenAIResponseChat(channel, model, apiKey, messages,
            tools: tools, thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens),
      _ => await _sendOpenAIChat(channel, model, apiKey, messages,
          tools: tools, thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens),
    };
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_responseMessage(response));
    }
    return _parseChatResponse(channel.type, response.body);
  }

  /// 流式聊天 — 返回增量 chunk 流，每个 chunk 是 {content, thinking, done, tool_calls}
  Stream<Map<String, dynamic>> sendChatStream({
    required ModelChannelRow channel,
    required ModelCatalogRow model,
    required String apiKey,
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) {
    switch (channel.type) {
      case 'anthropic':
        return _streamAnthropic(channel, model, apiKey, messages,
            tools: tools, thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens);
      case 'openai_responses':
        return _streamOpenAIResponse(channel, model, apiKey, messages,
            tools: tools, thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens);
      default:
        return _streamOpenAIChat(channel, model, apiKey, messages,
            tools: tools, thinkingEnabled: thinkingEnabled, thinkingEffort: thinkingEffort, maxTokens: maxTokens);
    }
  }

  // ────────── Anthropic 流式 ──────────

  Stream<Map<String, dynamic>> _streamAnthropic(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) async* {
    final systemPrompts = messages
        .where((item) => item['role'] == 'system')
        .map((item) => (item['content'] ?? '').toString())
        .where((item) => item.trim().isNotEmpty)
        .join('\n\n');
    final userMessages = messages
        .where((item) => item['role'] != 'system')
        .map((item) => _toAnthropicMessage(item))
        .toList();

    final body = <String, dynamic>{
      'model': model.providerModelId,
      'max_tokens': maxTokens,
      if (systemPrompts.isNotEmpty) 'system': systemPrompts,
      'messages': userMessages,
      'stream': true,
    };
    if (tools != null && tools.isNotEmpty) {
      body['tools'] = _toAnthropicTools(tools);
    }
    if (thinkingEnabled) {
      body['thinking'] = {'type': 'enabled', 'budget_tokens': 4096};
    } else {
      body['thinking'] = {'type': 'disabled'};
    }

    final request = http.Request('POST', _joinUri(channel, '/v1/messages'));
    request.headers.addAll(_authHeaders(channel, apiKey));
    request.body = jsonEncode(body);
    final streamed = await _client.send(request);

    // 跟踪当前 tool_use 块的状态
    Map<String, dynamic>? activeToolUse;
    String toolArgsJson = '';

    Map<String, dynamic>? emitToolUse() {
      if (activeToolUse == null) return null;
      final result = {
        'tool_use': {
          'id': activeToolUse!['id'] ?? '',
          'name': activeToolUse!['name'] ?? '',
          'arguments': toolArgsJson,
        }
      };
      activeToolUse = null;
      toolArgsJson = '';
      return result;
    }

    yield* _parseSSE(streamed.stream, (line) {
      if (!line.startsWith('data: ')) return null;
      final data = line.substring(6);
      try {
        final json = jsonDecode(data) as Map<String, dynamic>;
        final type = json['type'] as String? ?? '';
        switch (type) {
          case 'content_block_start':
            final block = json['content_block'] as Map<String, dynamic>? ?? {};
            final bType = block['type'] as String? ?? '';
            if (bType == 'tool_use') {
              // 先 emit 之前的 tool_use（如果有）
              final prev = emitToolUse();
              // 开始新的 tool_use
              activeToolUse = {'id': block['id'] ?? '', 'name': block['name'] ?? ''};
              toolArgsJson = '';
              return prev;
            }
            return null;
          case 'content_block_delta':
            final delta = json['delta'] as Map<String, dynamic>? ?? {};
            final dType = delta['type'] as String? ?? '';
            if (dType == 'text_delta') {
              return {'content': delta['text'] ?? ''};
            } else if (dType == 'thinking_delta') {
              return {'thinking': delta['thinking'] ?? ''};
            } else if (dType == 'input_json_delta') {
              toolArgsJson += (delta['partial_json'] ?? '').toString();
            }
            return null;
          case 'message_stop':
            final prev = emitToolUse();
            if (prev != null) return prev;
            return {'done': true};
          default:
            return null;
        }
      } catch (_) {
        return null;
      }
    });
    // Stream ended: emit any remaining tool_use + done
    final remaining = emitToolUse();
    if (remaining != null) yield remaining;
    yield {'done': true};
  }

  // ────────── OpenAI Chat 流式 ──────────

  Stream<Map<String, dynamic>> _streamOpenAIChat(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) async* {
    final body = <String, dynamic>{
      'model': model.providerModelId,
      'messages': messages,
      'temperature': 0.7,
      'stream': true,
      'stream_options': {'include_usage': true},
    };
    if (tools != null && tools.isNotEmpty) {
      final validTools = _toOpenAIChatTools(tools);
      if (validTools.isNotEmpty) {
        body['tools'] = validTools;
        body['tool_choice'] = 'auto';
      }
    }
    if (thinkingEnabled) {
      body['reasoning_effort'] = thinkingEffort.isNotEmpty ? thinkingEffort : 'medium';
    }

    final request = http.Request('POST', _joinUri(channel, '/v1/chat/completions'));
    request.headers.addAll(_authHeaders(channel, apiKey));
    request.body = jsonEncode(body);
    final streamed = await _client.send(request);

    // 按 index 跟踪 tool_calls
    final toolCallsByIndex = <int, Map<String, dynamic>>{};

    yield* _parseSSE(streamed.stream, (line) {
      if (!line.startsWith('data: ')) return null;
      final data = line.substring(6).trim();
      if (data == '[DONE]') {
        if (toolCallsByIndex.isNotEmpty) {
          final calls = toolCallsByIndex.values
              .where((tc) => (tc['name'] ?? '').toString().isNotEmpty)
              .map((tc) => {
                    'id': tc['id'] ?? '',
                    'type': 'function',
                    'function': {
                      'name': tc['name'] ?? '',
                      'arguments': tc['arguments'] ?? '',
                    },
                  })
              .toList();
          toolCallsByIndex.clear();
          return {'tool_calls': calls, 'done': true};
        }
        return {'done': true};
      }
      try {
        final json = jsonDecode(data) as Map<String, dynamic>;
        final choices = json['choices'] as List<dynamic>?;
        if (choices == null || choices.isEmpty) return null;
        final delta = (choices[0] as Map<String, dynamic>)['delta'] as Map<String, dynamic>?;
        if (delta == null) return null;

        // 增量 tool_calls
        final tcList = delta['tool_calls'] as List<dynamic>?;
        if (tcList != null) {
          for (final tc in tcList) {
            if (tc is! Map<String, dynamic>) continue;
            final idx = tc['index'] as int? ?? 0;
            final fn = tc['function'] as Map<String, dynamic>? ?? {};
            final existing = toolCallsByIndex[idx] ?? <String, dynamic>{};
            if (tc.containsKey('id')) existing['id'] = tc['id'];
            if (tc.containsKey('type')) existing['type'] = tc['type'];
            if (fn.containsKey('name')) existing['name'] = fn['name'];
            if (fn.containsKey('arguments')) {
              existing['arguments'] = (existing['arguments'] ?? '') + (fn['arguments'] ?? '').toString();
            }
            toolCallsByIndex[idx] = existing;
          }
        }

        return {
          'content': (delta['content'] ?? '').toString(),
          'thinking': (delta['reasoning_content'] ?? '').toString(),
        };
      } catch (_) {
        return null;
      }
    });
  }

  // ────────── OpenAI Responses 流式 ──────────

  Stream<Map<String, dynamic>> _streamOpenAIResponse(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) async* {
    final inputItems = <Map<String, dynamic>>[];
    for (final item in messages) {
      final role = (item['role'] ?? '').toString();
      final content = (item['content'] ?? '').toString();
      final toolCalls = item['tool_calls'];
      final toolCallId = (item['tool_call_id'] ?? '').toString();
      if (role == 'tool' && toolCallId.isNotEmpty) {
        inputItems.add({'type': 'function_call_output', 'call_id': toolCallId, 'output': content});
      } else if (toolCalls is List && toolCalls.isNotEmpty) {
        if (content.isNotEmpty) inputItems.add({'role': role, 'content': content});
        for (final tc in toolCalls) {
          if (tc is Map<String, dynamic>) {
            inputItems.add({
              'type': 'function_call',
              'call_id': tc['id'] ?? '',
              'name': tc['function']?['name'] ?? tc['name'] ?? '',
              'arguments': tc['function']?['arguments'] ?? tc['arguments'] ?? '',
            });
          }
        }
      } else if (role == 'user' || role == 'assistant' || role == 'system') {
        inputItems.add({'role': role, 'content': content});
      }
    }

    final body = <String, dynamic>{
      'model': model.providerModelId,
      'input': inputItems,
      'temperature': 0.7,
      'max_output_tokens': maxTokens,
      'stream': true,
    };
    if (tools != null && tools.isNotEmpty) {
      body['tools'] = _toOpenAIResponsesTools(tools);
    }
    if (thinkingEnabled) {
      body['reasoning'] = {'effort': thinkingEffort.isNotEmpty ? thinkingEffort : 'medium'};
    }

    final responseToolCalls = <String, Map<String, dynamic>>{};
    final emittedToolCallKeys = <String>{};

    Map<String, dynamic>? emitResponseToolCall(String key) {
      if (emittedToolCallKeys.contains(key)) return null;
      final tc = responseToolCalls[key];
      if (tc == null) return null;
      final name = (tc['name'] ?? '').toString();
      if (name.isEmpty) return null;
      emittedToolCallKeys.add(key);
      return {
        'tool_calls': [
          {
            'id': tc['call_id'] ?? tc['id'] ?? key,
            'type': 'function',
            'function': {
              'name': name,
              'arguments': (tc['arguments'] ?? '').toString(),
            },
          }
        ],
      };
    }

    final request = http.Request('POST', _joinUri(channel, '/v1/responses'));
    request.headers.addAll(_authHeaders(channel, apiKey));
    request.body = jsonEncode(body);
    final streamed = await _client.send(request);
    yield* _parseSSE(streamed.stream, (line) {
      if (!line.startsWith('data: ')) return null;
      final data = line.substring(6).trim();
      if (data.isEmpty || data == '[DONE]') return null;
      try {
        final json = jsonDecode(data) as Map<String, dynamic>;
        final type = json['type'] as String? ?? '';
        if (type == 'response.output_text.delta') {
          return {'content': (json['delta'] ?? '').toString()};
        }
        if (type == 'response.output_item.added' ||
            type == 'response.output_item.done') {
          final item = json['item'];
          if (item is Map<String, dynamic> && item['type'] == 'function_call') {
            final key = (item['id'] ?? item['call_id'] ?? json['output_index'] ?? '')
                .toString();
            if (key.isNotEmpty) {
              final existing = responseToolCalls[key] ?? <String, dynamic>{};
              existing['id'] = item['id'] ?? existing['id'] ?? key;
              existing['call_id'] = item['call_id'] ?? existing['call_id'] ?? key;
              existing['name'] = item['name'] ?? existing['name'] ?? '';
              existing['arguments'] =
                  item['arguments'] ?? existing['arguments'] ?? '';
              responseToolCalls[key] = existing;
              if (type == 'response.output_item.done') {
                return emitResponseToolCall(key);
              }
            }
          }
          return null;
        }
        if (type == 'response.function_call_arguments.delta' ||
            type == 'response.function_call_arguments.done') {
          final key = (json['item_id'] ?? json['call_id'] ?? json['output_index'] ?? '')
              .toString();
          if (key.isEmpty) return null;
          final existing = responseToolCalls[key] ?? <String, dynamic>{};
          existing['id'] = existing['id'] ?? key;
          existing['call_id'] = existing['call_id'] ?? key;
          if (type == 'response.function_call_arguments.delta') {
            existing['arguments'] =
                (existing['arguments'] ?? '').toString() +
                    (json['delta'] ?? '').toString();
          } else {
            existing['arguments'] = json['arguments'] ?? existing['arguments'] ?? '';
            final item = json['item'];
            if (item is Map<String, dynamic>) {
              existing['name'] = item['name'] ?? existing['name'] ?? '';
            }
          }
          responseToolCalls[key] = existing;
          if (type == 'response.function_call_arguments.done') {
            return emitResponseToolCall(key);
          }
          return null;
        }
        if (type == 'response.completed') return {'done': true};
        return null;
      } catch (_) {
        return null;
      }
    });
  }

  /// 通用 SSE 解析器
  /// 处理网络字节流中的 UTF-8 数据，按行分割后调用 parseLine 解析。
  /// 自动处理：UTF-8 不完整字节序列、流结束后的残留行、行内 JSON 异常。
  Stream<Map<String, dynamic>> _parseSSE(
    Stream<List<int>> byteStream,
    Map<String, dynamic>? Function(String line) parseLine,
  ) async* {
    var buffer = '';
    await for (final chunk in byteStream) {
      buffer += utf8.decode(chunk, allowMalformed: true);
      for (;;) {
        final nl = buffer.indexOf('\n');
        if (nl < 0) break;
        final line = buffer.substring(0, nl).trimRight();
        buffer = buffer.substring(nl + 1);
        if (line.isEmpty) continue;
        try {
          final result = parseLine(line);
          if (result != null) yield result;
        } catch (_) {
          // 跳过无法解析的行，避免单行错误导致整条流中断
        }
      }
    }
    // 流结束后处理残留数据（无尾随换行的情况，如连接中断）
    if (buffer.trimRight().isNotEmpty) {
      try {
        final result = parseLine(buffer.trimRight());
        if (result != null) yield result;
      } catch (_) {}
    }
  }

  Future<http.Response> _sendAnthropicChat(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) {
    final systemPrompts = messages
        .where((item) => item['role'] == 'system')
        .map((item) => (item['content'] ?? '').toString())
        .where((item) => item.trim().isNotEmpty)
        .join('\n\n');
    final userMessages = messages
        .where((item) => item['role'] != 'system')
        .map((item) => _toAnthropicMessage(item))
        .toList();

    final body = <String, dynamic>{
      'model': model.providerModelId,
      'max_tokens': maxTokens,
      if (systemPrompts.isNotEmpty) 'system': systemPrompts,
      'messages': userMessages,
    };
    if (tools != null && tools.isNotEmpty) {
      body['tools'] = _toAnthropicTools(tools);
    }
    if (thinkingEnabled) {
      body['thinking'] = {
        'type': 'enabled',
        'budget_tokens': 4096,
      };
    } else {
      body['thinking'] = {'type': 'disabled'};
    }

    return _client
        .post(
          _joinUri(channel, '/v1/messages'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode(body),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Map<String, dynamic> _toAnthropicMessage(Map<String, dynamic> item) {
    final role = item['role'] == 'assistant' ? 'assistant' : 'user';

    // tool 角色转为 user + tool_result content
    if (item['role'] == 'tool') {
      return {
        'role': 'user',
        'content': [
          {
            'type': 'tool_result',
            'tool_use_id': item['tool_call_id'] ?? '',
            'content': (item['content'] ?? '').toString(),
          },
        ],
      };
    }

    // assistant 带 tool_calls
    final toolCalls = item['tool_calls'];
    if (toolCalls is List && toolCalls.isNotEmpty) {
      final contents = <Map<String, dynamic>>[];
      final text = (item['content'] ?? '').toString();
      if (text.isNotEmpty) {
        contents.add({'type': 'text', 'text': text});
      }
      for (final tc in toolCalls) {
        if (tc is Map<String, dynamic>) {
          Map<String, dynamic> input;
          try {
            input = (jsonDecode((tc['function']?['arguments'] ?? '{}')
                    .toString()) as Map<String, dynamic>);
          } catch (_) {
            input = {};
          }
          contents.add({
            'type': 'tool_use',
            'id': tc['id'] ?? '',
            'name': tc['function']?['name'] ?? tc['name'] ?? '',
            'input': input,
          });
        }
      }
      return {'role': 'assistant', 'content': contents};
    }

    return {
      'role': role,
      'content': (item['content'] ?? '').toString(),
    };
  }

  /// OpenAI Chat Completions 格式 -> Anthropic 格式
  List<Map<String, dynamic>> _toAnthropicTools(
      List<Map<String, dynamic>> tools) {
    return tools.map((t) {
      final func = t['function'] as Map<String, dynamic>? ?? {};
      return {
        'name': (func['name'] ?? '').toString(),
        'description': (func['description'] ?? '').toString(),
        'input_schema': func['parameters'] ?? {},
      };
    }).where((t) => (t['name'] as String).isNotEmpty).toList();
  }

  /// 过滤并确保 OpenAI Chat Completions 工具格式有效
  List<Map<String, dynamic>> _toOpenAIChatTools(
      List<Map<String, dynamic>> tools) {
    return tools.where((t) {
      final func = t['function'] as Map<String, dynamic>?;
      if (func == null) return false;
      final name = (func['name'] ?? '').toString();
      return name.isNotEmpty;
    }).toList();
  }

  /// OpenAI Chat Completions 格式 -> OpenAI Responses 格式
  List<Map<String, dynamic>> _toOpenAIResponsesTools(
      List<Map<String, dynamic>> tools) {
    return tools.map((t) {
      final func = t['function'] as Map<String, dynamic>? ?? {};
      return {
        'type': 'function',
        'name': (func['name'] ?? '').toString(),
        'description': (func['description'] ?? '').toString(),
        'parameters': func['parameters'] ?? {},
      };
    }).where((t) => (t['name'] as String).isNotEmpty).toList();
  }

  Future<http.Response> _sendOpenAIChat(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) {
    final body = <String, dynamic>{
      'model': model.providerModelId,
      'messages': messages,
      'temperature': 0.7,
    };
    if (tools != null && tools.isNotEmpty) {
      final validTools = _toOpenAIChatTools(tools);
      if (validTools.isNotEmpty) {
        body['tools'] = validTools;
        body['tool_choice'] = 'auto';
      }
    }
    if (thinkingEnabled) {
      body['thinking'] = {'type': 'enabled'};
      if (thinkingEffort.isNotEmpty) {
        body['reasoning_effort'] = thinkingEffort;
      }
    } else {
      body['thinking'] = {'type': 'disabled'};
    }

    return _client
        .post(
          _joinUri(channel, '/v1/chat/completions'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode(body),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Future<http.Response> _sendOpenAIResponseChat(
    ModelChannelRow channel,
    ModelCatalogRow model,
    String apiKey,
    List<Map<String, dynamic>> messages, {
    List<Map<String, dynamic>>? tools,
    bool thinkingEnabled = false,
    String thinkingEffort = '',
    int maxTokens = 4096,
  }) {
    final inputItems = <Map<String, dynamic>>[];
    for (final item in messages) {
      final role = (item['role'] ?? '').toString();
      final content = (item['content'] ?? '').toString();
      final toolCalls = item['tool_calls'];
      final toolCallId = (item['tool_call_id'] ?? '').toString();

      if (role == 'tool' && toolCallId.isNotEmpty) {
        inputItems.add({
          'type': 'function_call_output',
          'call_id': toolCallId,
          'output': content,
        });
      } else if (toolCalls is List && toolCalls.isNotEmpty) {
        if (content.isNotEmpty) {
          inputItems.add({'role': role, 'content': content});
        }
        for (final tc in toolCalls) {
          if (tc is Map<String, dynamic>) {
            inputItems.add({
              'type': 'function_call',
              'call_id': tc['id'] ?? '',
              'name': tc['function']?['name'] ?? tc['name'] ?? '',
              'arguments': tc['function']?['arguments'] ?? tc['arguments'] ?? '',
            });
          }
        }
      } else if (role == 'user' || role == 'assistant' || role == 'system') {
        inputItems.add({'role': role, 'content': content});
      }
    }

    final body = <String, dynamic>{
      'model': model.providerModelId,
      'input': inputItems,
      'temperature': 0.7,
      'max_output_tokens': maxTokens,
    };
    if (tools != null && tools.isNotEmpty) {
      body['tools'] = _toOpenAIResponsesTools(tools);
    }
    if (thinkingEnabled) {
      body['thinking'] = {'type': 'enabled'};
      if (thinkingEffort.isNotEmpty) {
        body['reasoning_effort'] = thinkingEffort;
      }
    } else {
      body['thinking'] = {'type': 'disabled'};
    }

    return _client
        .post(
          _joinUri(channel, '/v1/responses'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode(body),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Future<List<String>> fetchModels({
    required ModelChannelRow channel,
    required String apiKey,
  }) async {
    final uri = _modelsUri(channel);
    final response = await _client
        .get(uri, headers: _authHeaders(channel, apiKey))
        .timeout(Duration(seconds: channel.timeoutSeconds));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_responseMessage(response));
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    if (data is! List) {
      return const [];
    }
    return data
        .map((item) {
          if (item is String) return item;
          if (item is Map<String, dynamic>) {
            return item['id']?.toString() ?? item['name']?.toString() ?? '';
          }
          return '';
        })
        .where((id) => id.isNotEmpty)
        .toList();
  }

  Future<http.Response> _postAnthropicMessage(
    ModelChannelRow channel,
    String apiKey,
    String model,
  ) {
    return _client
        .post(
          _joinUri(channel, '/v1/messages'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode({
            'model': model,
            'max_tokens': 50,
            'messages': [
              {'role': 'user', 'content': '回复1'},
            ],
          }),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Future<http.Response> _postOpenAIChat(
    ModelChannelRow channel,
    String apiKey,
    String model,
  ) {
    return _client
        .post(
          _joinUri(channel, '/v1/chat/completions'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode({
            'model': model,
            'messages': [
              {'role': 'user', 'content': '回复1'},
            ],
            'temperature': 0.1,
            'max_tokens': 50,
          }),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Future<http.Response> _postOpenAIResponse(
    ModelChannelRow channel,
    String apiKey,
    String model,
  ) {
    return _client
        .post(
          _joinUri(channel, '/v1/responses'),
          headers: _authHeaders(channel, apiKey),
          body: jsonEncode({
            'model': model,
            'input': '回复1',
            'temperature': 0.1,
            'max_output_tokens': 50,
          }),
        )
        .timeout(Duration(seconds: channel.timeoutSeconds));
  }

  Uri _modelsUri(ModelChannelRow channel) {
    return _joinUri(channel, '/v1/models');
  }

  Map<String, String> _authHeaders(ModelChannelRow channel, String apiKey) {
    final headers = <String, String>{
      HttpHeaders.acceptHeader: 'application/json',
      HttpHeaders.contentTypeHeader: 'application/json',
    };
    if (channel.type == 'anthropic') {
      headers['x-api-key'] = apiKey;
      headers['anthropic-version'] = '2023-06-01';
    } else {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $apiKey';
    }

    final customHeaders = _decodeJsonObject(channel.headers);
    for (final entry in customHeaders.entries) {
      headers[entry.key] = entry.value.toString();
    }
    return headers;
  }

  Uri _joinUri(ModelChannelRow channel, String path) {
    final trimmedBaseUrl = channel.baseUrl.trim();
    if (channel.type == 'openai_compatible' && trimmedBaseUrl.isEmpty) {
      throw Exception('base_url is required');
    }
    final fallback = channel.type == 'anthropic'
        ? 'https://api.anthropic.com'
        : 'https://api.openai.com';
    final base = trimmedBaseUrl.isEmpty
        ? fallback
        : trimmedBaseUrl.replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$base$path');
  }

  Map<String, dynamic> _decodeJsonObject(String text) {
    if (text.trim().isEmpty) {
      return const {};
    }
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return const {};
  }

  ChatResponse _parseChatResponse(String channelType, String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return ChatResponse(reply: body);
    }

    final result = switch (channelType) {
      'anthropic' => _parseAnthropicResponse(decoded),
      'openai_responses' => _parseOpenAIResponsesResponse(decoded),
      _ => _parseOpenAIChatResponse(decoded),
    };
    final usage = decoded['usage'];
    return ChatResponse(
      reply: result.reply,
      thinking: result.thinking,
      toolCalls: result.toolCalls,
      usage: usage is Map<String, dynamic>
          ? UsageInfo.fromJson({
              'input_tokens': usage['input_tokens'] ?? usage['prompt_tokens'],
              'output_tokens':
                  usage['output_tokens'] ?? usage['completion_tokens'],
            })
          : const UsageInfo(),
    );
  }

  _ParsedResponse _parseAnthropicResponse(Map<String, dynamic> decoded) {
    final toolCalls = <ToolCall>[];
    final textParts = <String>[];
    final thinkingParts = <String>[];
    final content = decoded['content'];
    if (content is List) {
      for (final item in content) {
        if (item is! Map<String, dynamic>) continue;
        switch (item['type']) {
          case 'text':
            final text = item['text']?.toString() ?? '';
            if (text.isNotEmpty) textParts.add(text);
            break;
          case 'tool_use':
            final name = item['name']?.toString() ?? '';
            if (name.isNotEmpty) {
              toolCalls.add(ToolCall(
                id: item['id']?.toString() ?? '',
                type: 'function',
                name: name,
                arguments: jsonEncode(item['input'] ?? {}),
              ));
            }
            break;
          case 'thinking':
            final t = item['thinking']?.toString() ?? '';
            if (t.isNotEmpty) thinkingParts.add(t);
            break;
          case 'redacted_thinking':
            // 已脱敏思考内容，无法展示
            break;
        }
      }
    }
    return _ParsedResponse(
      reply: textParts.join('\n'),
      thinking: thinkingParts.join('\n'),
      toolCalls: toolCalls,
    );
  }

  _ParsedResponse _parseOpenAIChatResponse(Map<String, dynamic> decoded) {
    final toolCalls = <ToolCall>[];
    var reply = '';
    var reasoning = '';
    final choices = decoded['choices'];
    if (choices is List && choices.isNotEmpty) {
      final first = choices.first;
      if (first is Map<String, dynamic>) {
        final message = first['message'];
        if (message is Map<String, dynamic>) {
          reply = (message['content'] ?? '').toString();
          reasoning = (message['reasoning_content'] ?? '').toString();
          final tcList = message['tool_calls'];
          if (tcList is List) {
            for (final tc in tcList) {
              if (tc is Map<String, dynamic>) {
                final name = tc['function']?['name']?.toString() ?? '';
                if (name.isEmpty) continue;
                toolCalls.add(ToolCall(
                  id: tc['id']?.toString() ?? '',
                  type: tc['type']?.toString() ?? 'function',
                  name: name,
                  arguments:
                      tc['function']?['arguments']?.toString() ?? '{}',
                ));
              }
            }
          }
        }
      }
    }
    return _ParsedResponse(reply: reply, thinking: reasoning, toolCalls: toolCalls);
  }

  _ParsedResponse _parseOpenAIResponsesResponse(Map<String, dynamic> decoded) {
    final toolCalls = <ToolCall>[];
    final textParts = <String>[];
    final thinkingParts = <String>[];
    final output = decoded['output'];
    if (output is List) {
      for (final item in output) {
        if (item is! Map<String, dynamic>) continue;
        final type = item['type']?.toString() ?? '';
        if (type == 'function_call') {
          final name = item['name']?.toString() ?? '';
          if (name.isNotEmpty) {
            toolCalls.add(ToolCall(
              id: item['call_id']?.toString() ?? item['id']?.toString() ?? '',
              type: 'function',
              name: name,
              arguments: item['arguments']?.toString() ??
                  jsonEncode(item['input'] ?? {}),
            ));
          }
        } else if (type == 'reasoning') {
          final content = item['content'];
          if (content is List) {
            for (final part in content) {
              if (part is Map<String, dynamic>) {
                final text = part['text']?.toString() ?? '';
                if (text.isNotEmpty) thinkingParts.add(text);
              }
            }
          }
        } else {
          final content = item['content'];
          if (content is List) {
            for (final part in content) {
              if (part is Map<String, dynamic>) {
                final type = part['type']?.toString() ?? '';
                if (type == 'reasoning_text') continue;
                final text = part['text']?.toString() ??
                    part['output_text']?.toString() ?? '';
                if (text.isNotEmpty) textParts.add(text);
              }
            }
          }
        }
      }
    }
    final outputText = decoded['output_text']?.toString() ?? '';
    return _ParsedResponse(
      reply: outputText.isNotEmpty ? outputText : textParts.join('\n'),
      thinking: thinkingParts.join('\n'),
      toolCalls: toolCalls,
    );
  }

  String _responseMessage(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) {
      return response.statusCode >= 200 && response.statusCode < 300
          ? '测试成功'
          : 'HTTP ${response.statusCode}';
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic>) {
          return error['message']?.toString() ?? 'HTTP ${response.statusCode}';
        }
        return decoded['message']?.toString() ??
            decoded['id']?.toString() ??
            'HTTP ${response.statusCode}';
      }
    } catch (_) {}
    return body.length > 160 ? body.substring(0, 160) : body;
  }

  void dispose() {
    _client.close();
  }
}

class _ParsedResponse {
  final String reply;
  final String thinking;
  final List<ToolCall> toolCalls;

  const _ParsedResponse({this.reply = '', this.thinking = '', this.toolCalls = const []});
}
