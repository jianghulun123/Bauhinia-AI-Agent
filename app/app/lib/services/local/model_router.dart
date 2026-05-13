import '../../database/app_database.dart';
import '../../repositories/channel_repository.dart';
import '../../repositories/model_repository.dart';
import '../secure/secret_store.dart';

class RoutedModel {
  final ModelChannelRow channel;
  final ModelCatalogRow model;
  final String apiKey;

  const RoutedModel({
    required this.channel,
    required this.model,
    required this.apiKey,
  });
}

class ModelRouter {
  final ChannelRepository _channels;
  final ModelRepository _models;
  final SecretStore _secrets;

  const ModelRouter(this._channels, this._models, this._secrets);

  Future<RoutedModel> selectById(int channelId, int modelId) async {
    final channel = await _channels.get(channelId);
    if (channel != null && channel.enabled) {
      final models = await _models.listByChannel(channelId);
      ModelCatalogRow? found;
      for (final m in models) {
        if (m.id == modelId && m.enabled) {
          found = m;
          break;
        }
      }
      final model = found;
      if (model != null) {
        final apiKey = await _secrets.read(channel.apiKeyRef);
        if (apiKey != null && apiKey.trim().isNotEmpty) {
          return RoutedModel(channel: channel, model: model, apiKey: apiKey);
        }
      }
    }
    return selectDefault();
  }

  Future<RoutedModel> selectDefault() async {
    final channels = await _channels.list();
    final enabledChannels = channels.where((item) => item.enabled).toList();
    if (enabledChannels.isEmpty) {
      throw Exception('未找到启用的模型渠道，请先在设置中启用渠道');
    }

    var hasEnabledModel = false;
    var hasMissingApiKey = false;
    for (final channel in enabledChannels) {
      final models = await _models.listByChannel(channel.id);
      final enabledModels = models.where((item) => item.enabled).toList();
      if (enabledModels.isEmpty) {
        continue;
      }
      hasEnabledModel = true;

      final apiKey = await _secrets.read(channel.apiKeyRef);
      if (apiKey == null || apiKey.trim().isEmpty) {
        hasMissingApiKey = true;
        continue;
      }

      return RoutedModel(
        channel: channel,
        model: enabledModels.first,
        apiKey: apiKey,
      );
    }

    if (!hasEnabledModel) {
      throw Exception('启用渠道下没有可用模型，请先拉取并启用模型');
    }
    if (hasMissingApiKey) {
      throw Exception('可用模型所属渠道未配置 API Key，请先在设置中保存 API Key');
    }
    throw Exception('未找到可用模型');
  }
}
