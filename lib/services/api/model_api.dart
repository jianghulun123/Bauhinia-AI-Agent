import '../../models/model_catalog.dart';
import 'api_client.dart';

class ModelApi {
  final ApiClient _client;

  ModelApi(this._client);

  Future<List<ModelCatalog>> listByChannel(int channelId) async {
    final resp = await _client.get('/api/channels/$channelId/models');
    final list = resp['data'] as List<dynamic>;
    return list
        .map((e) => ModelCatalog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ModelCatalog> create(ModelCatalog model) async {
    final resp = await _client.post('/api/models', body: model.toJson());
    return ModelCatalog.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<ModelCatalog> get(int id) async {
    final resp = await _client.get('/api/models/$id');
    return ModelCatalog.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<ModelCatalog> update(int id, ModelCatalog model) async {
    final resp = await _client.put('/api/models/$id', body: model.toJson());
    return ModelCatalog.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/models/$id');
  }

  Future<Map<String, dynamic>> testGeneration(int id, {String? prompt}) async {
    final resp = await _client.post(
      '/api/models/$id/test/generation',
      body: {'prompt': prompt ?? 'Hello'},
    );
    return resp as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> testStreaming(int id, {String? prompt}) async {
    final resp = await _client.post(
      '/api/models/$id/test/streaming',
      body: {'prompt': prompt ?? 'Hello'},
    );
    return resp as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> testThinking(int id, {String? prompt}) async {
    final resp = await _client.post(
      '/api/models/$id/test/thinking',
      body: {'prompt': prompt ?? 'Hello'},
    );
    return resp as Map<String, dynamic>;
  }
}
