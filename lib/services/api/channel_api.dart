import '../../models/channel.dart';
import 'api_client.dart';

class ChannelApi {
  final ApiClient _client;

  ChannelApi(this._client);

  Future<List<ModelChannel>> list() async {
    final resp = await _client.get('/api/channels');
    final list = resp['data'] as List<dynamic>;
    return list
        .map((e) => ModelChannel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ModelChannel> get(int id) async {
    final resp = await _client.get('/api/channels/$id');
    return ModelChannel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<ModelChannel> create(ModelChannel channel) async {
    final resp = await _client.post('/api/channels', body: channel.toJson());
    return ModelChannel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<ModelChannel> update(int id, ModelChannel channel) async {
    final resp = await _client.put('/api/channels/$id', body: channel.toJson());
    return ModelChannel.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/channels/$id');
  }

  Future<Map<String, dynamic>> testConnectivity(int id) async {
    final resp = await _client.post('/api/channels/$id/test');
    return resp as Map<String, dynamic>;
  }

  Future<List<dynamic>> fetchModels(int id) async {
    final resp = await _client.post('/api/channels/$id/fetch-models');
    return resp['data'] as List<dynamic>;
  }
}
