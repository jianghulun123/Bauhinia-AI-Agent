import 'package:drift/drift.dart';

import '../../database/app_database.dart' hide ModelCatalog;
import '../../models/channel.dart';
import '../../models/model_catalog.dart';
import '../../repositories/channel_repository.dart';
import '../../repositories/model_repository.dart';
import '../secure/secret_store.dart';
import 'model_adapter.dart';

class ChannelService {
  final ChannelRepository _channels;
  final ModelRepository _models;
  final SecretStore _secrets;
  final ModelAdapter _adapter;

  const ChannelService(
    this._channels,
    this._models,
    this._secrets,
    this._adapter,
  );

  Future<List<ModelChannel>> list() async {
    final rows = await _channels.list();
    return rows.map(_channelFromRow).toList();
  }

  Future<ModelChannel?> get(int id) async {
    final row = await _channels.get(id);
    return row == null ? null : _channelFromRow(row);
  }

  Future<ModelChannel> save(ModelChannel channel) async {
    if (channel.id > 0) {
      return _update(channel);
    }
    return _create(channel);
  }

  Future<void> delete(int id) async {
    final existing = await _channels.get(id);
    if (existing == null) {
      return;
    }
    await _models.deleteByChannel(id);
    await _channels.delete(id);
    await _secrets.delete(existing.apiKeyRef);
  }

  Future<Map<String, dynamic>> testConnectivity(int id) async {
    final channel = await _requireChannel(id);
    final apiKey = await _requireApiKey(channel);
    try {
      final modelIds =
          await _adapter.fetchModels(channel: channel, apiKey: apiKey);
      final message =
          modelIds.isEmpty ? '测试成功' : '测试成功，发现 ${modelIds.length} 个模型';
      await _channels.updateChannel(
        id,
        ModelChannelsCompanion(
          lastTestStatus: const Value('success'),
          lastTestMessage: Value(message),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return {'success': true, 'message': message};
    } catch (e) {
      final message = e.toString();
      await _channels.updateChannel(
        id,
        ModelChannelsCompanion(
          lastTestStatus: const Value('error'),
          lastTestMessage: Value(message),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return {'success': false, 'message': message};
    }
  }

  Future<List<ModelCatalog>> fetchModels(int id) async {
    final channel = await _requireChannel(id);
    final apiKey = await _requireApiKey(channel);
    final modelIds =
        await _adapter.fetchModels(channel: channel, apiKey: apiKey);
    final now = DateTime.now();
    for (final modelId in modelIds) {
      final existing = await _models.findByProviderModelId(
        channelId: id,
        providerModelId: modelId,
      );
      if (existing != null) {
        continue;
      }
      await _models.create(
        ModelCatalogCompanion(
          channelId: Value(id),
          providerModelId: Value(modelId),
          displayName: Value(modelId),
          enabled: const Value(true),
          source: const Value('remote'),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
    final rows = await _models.listByChannel(id);
    return rows.map(_modelFromRow).toList();
  }

  Future<ModelChannel> _create(ModelChannel channel) async {
    final now = DateTime.now();
    final id = await _channels.create(
      ModelChannelsCompanion(
        name: Value(channel.name),
        type: Value(channel.type),
        baseUrl: Value(channel.baseUrl),
        enabled: Value(channel.enabled),
        priority: Value(channel.priority),
        timeoutSeconds: Value(channel.timeoutSeconds),
        maxRetries: Value(channel.maxRetries),
        headers: Value(channel.headers),
        extraBody: Value(channel.extraBody),
        disabledParams: Value(channel.disabledParams),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    if (channel.apiKey.isNotEmpty) {
      final ref = _apiKeyRef(id);
      await _secrets.save(ref, channel.apiKey);
      await _channels.updateChannel(
        id,
        ModelChannelsCompanion(
          apiKeyRef: Value(ref),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
    final created = await _channels.get(id);
    return _channelFromRow(created!);
  }

  Future<ModelChannel> _update(ModelChannel channel) async {
    final existing = await _requireChannel(channel.id);
    var apiKeyRef = existing.apiKeyRef;
    if (channel.apiKey.isNotEmpty) {
      apiKeyRef = apiKeyRef.isEmpty ? _apiKeyRef(channel.id) : apiKeyRef;
      await _secrets.save(apiKeyRef, channel.apiKey);
    }
    await _channels.updateChannel(
      channel.id,
      ModelChannelsCompanion(
        name: Value(channel.name),
        type: Value(channel.type),
        baseUrl: Value(channel.baseUrl),
        apiKeyRef: Value(apiKeyRef),
        enabled: Value(channel.enabled),
        priority: Value(channel.priority),
        timeoutSeconds: Value(channel.timeoutSeconds),
        maxRetries: Value(channel.maxRetries),
        headers: Value(channel.headers),
        extraBody: Value(channel.extraBody),
        disabledParams: Value(channel.disabledParams),
        updatedAt: Value(DateTime.now()),
      ),
    );
    final updated = await _channels.get(channel.id);
    return _channelFromRow(updated!);
  }

  Future<ModelChannelRow> _requireChannel(int id) async {
    final channel = await _channels.get(id);
    if (channel == null) {
      throw Exception('渠道不存在');
    }
    return channel;
  }

  Future<String> _requireApiKey(ModelChannelRow channel) async {
    final apiKey = await _secrets.read(channel.apiKeyRef);
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('未配置 API Key');
    }
    return apiKey;
  }

  String _apiKeyRef(int id) => 'model_channel:$id:api_key';

  ModelChannel _channelFromRow(ModelChannelRow row) {
    return ModelChannel(
      id: row.id,
      name: row.name,
      type: row.type,
      baseUrl: row.baseUrl,
      apiKeyRef: row.apiKeyRef,
      enabled: row.enabled,
      priority: row.priority,
      timeoutSeconds: row.timeoutSeconds,
      maxRetries: row.maxRetries,
      headers: row.headers,
      extraBody: row.extraBody,
      disabledParams: row.disabledParams,
      lastTestStatus: row.lastTestStatus,
      lastTestMessage: row.lastTestMessage,
      createdAt: row.createdAt.toIso8601String(),
      updatedAt: row.updatedAt.toIso8601String(),
    );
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
