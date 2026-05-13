import '../../models/agent.dart';
import '../../models/chat.dart';
import 'api_client.dart';

class AgentApi {
  final ApiClient _client;

  AgentApi(this._client);

  Future<List<Agent>> list() async {
    final resp = await _client.get('/api/agents');
    final list = resp['data'] as List<dynamic>;
    return list.map((e) => Agent.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Agent> getDefault() async {
    final resp = await _client.get('/api/agent-default');
    return Agent.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Agent> get(int id) async {
    final resp = await _client.get('/api/agents/$id');
    return Agent.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Agent> create(Agent agent) async {
    final resp = await _client.post('/api/agents', body: agent.toJson());
    return Agent.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Agent> update(int id, Agent agent) async {
    final resp = await _client.put('/api/agents/$id', body: agent.toJson());
    return Agent.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/agents/$id');
  }

  Future<ChatResponse> chat(
    int agentId,
    String message, {
    String? sessionId,
    List<Map<String, dynamic>>? history,
  }) async {
    final body = <String, dynamic>{
      'message': message,
      if (sessionId != null) 'session_id': sessionId,
      if (history != null) 'history': history,
    };
    final resp = await _client.post('/api/agents/$agentId/chat', body: body);
    return ChatResponse.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<ChatResponse> chatDefault(
    String message, {
    String? sessionId,
    List<Map<String, dynamic>>? history,
  }) async {
    final body = <String, dynamic>{
      'message': message,
      if (sessionId != null) 'session_id': sessionId,
      if (history != null) 'history': history,
    };
    final resp = await _client.post('/api/chat', body: body);
    return ChatResponse.fromJson(resp['data'] as Map<String, dynamic>);
  }
}
