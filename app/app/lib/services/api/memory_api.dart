import '../../models/memory.dart';
import 'api_client.dart';

class MemoryApi {
  final ApiClient _client;

  MemoryApi(this._client);

  Future<List<MemoryEntry>> list({int? agentId, String? level}) async {
    final query = <String, String>{
      if (agentId != null) 'agent_id': agentId.toString(),
      if (level != null) 'level': level,
    };
    final resp = await _client.get('/api/memories', query: query);
    final list = resp['data'] as List<dynamic>;
    return list
        .map((e) => MemoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> get(int id) async {
    final resp = await _client.get('/api/memories/$id');
    return resp['data'] as Map<String, dynamic>;
  }

  Future<MemoryEntry> create({
    required int agentId,
    required String title,
    required String content,
    String level = 'L2',
    String type = '',
    int importance = 0,
    List<String> tags = const [],
    String source = 'user',
  }) async {
    final resp = await _client.post(
      '/api/memories',
      body: {
        'agent_id': agentId,
        'title': title,
        'content': content,
        'level': level,
        'type': type,
        'importance': importance,
        'tags': tags,
        'source': source,
      },
    );
    return MemoryEntry.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<MemoryEntry> update(int id, String content) async {
    final resp = await _client.put(
      '/api/memories/$id',
      body: {'content': content},
    );
    return MemoryEntry.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/memories/$id');
  }

  Future<List<Map<String, dynamic>>> search(
    int agentId,
    String query, {
    int limit = 5,
  }) async {
    final resp = await _client.get(
      '/api/memory-search',
      query: {
        'agent_id': agentId.toString(),
        'q': query,
        'limit': limit.toString(),
      },
    );
    final list = resp['data'] as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> cleanL1(int agentId) async {
    await _client.post(
      '/api/memory-clean-l1',
      query: {'agent_id': agentId.toString()},
    );
  }
}
