import 'package:drift/drift.dart';

import '../../database/app_database.dart' hide ModelCatalog;
import '../../models/model_catalog.dart';
import '../../repositories/channel_repository.dart';
import '../../repositories/model_repository.dart';
import '../secure/secret_store.dart';
import 'model_adapter.dart';

class ModelService {
  final ModelRepository _models;
  final ChannelRepository _channels;
  final SecretStore _secrets;
  final ModelAdapter _adapter;

  const ModelService(
    this._models,
    this._channels,
    this._secrets,
    this._adapter,
  );

  Future<List<ModelCatalog>> listByChannel(int channelId) async {
    final rows = await _models.listByChannel(channelId);
    return rows.map(_modelFromRow).toList();
  }

  Future<Map<String, dynamic>> testGeneration(int id) async {
    final model = await _models.get(id);
    if (model == null) {
      throw Exception('模型不存在');
    }
    final channel = await _channels.get(model.channelId);
    if (channel == null) {
      throw Exception('渠道不存在');
    }
    final apiKey = await _secrets.read(channel.apiKeyRef);
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('未配置 API Key');
    }

    final result = await _adapter.testGeneration(
      channel: channel,
      apiKey: apiKey,
      model: model.providerModelId,
    );
    await _models.updateModel(
      id,
      ModelCatalogCompanion(
        lastTestStatus: Value(result.success ? 'success' : 'error'),
        lastTestMessage: Value(result.message),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return {
      'data': {'success': result.success, 'message': result.message},
    };
  }

  ModelCatalog _modelFromRow(ModelCatalogRow row) {
    return ModelCatalog(
      id: row.id,
      channelId: row.channelId,
      providerModelId: row.providerModelId,
      displayName: row.displayName,
      enabled: row.enabled,
      capabilities: row.capabilities,
      limits: row.limits,
      defaultParams: row.defaultParams,
      source: row.source,
      lastTestStatus: row.lastTestStatus,
      lastTestMessage: row.lastTestMessage,
      createdAt: row.createdAt.toIso8601String(),
      updatedAt: row.updatedAt.toIso8601String(),
    );
  }
}
