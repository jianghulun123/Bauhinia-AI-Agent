// DEV-ONLY: Go Core HTTP API Providers。
// 所有功能页面已切换为本地 Dart Service (local_providers.dart)，
// 此文件保留仅供开发调试使用。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'agent_api.dart';
import 'api_client.dart';
import 'channel_api.dart';
import 'memory_api.dart';
import 'model_api.dart';
import 'shizuku_api.dart';
import 'skill_api.dart';
import 'workflow_api.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.dispose);
  return client;
});

final channelApiProvider = Provider<ChannelApi>((ref) {
  return ChannelApi(ref.read(apiClientProvider));
});

final modelApiProvider = Provider<ModelApi>((ref) {
  return ModelApi(ref.read(apiClientProvider));
});

final agentApiProvider = Provider<AgentApi>((ref) {
  return AgentApi(ref.read(apiClientProvider));
});

final memoryApiProvider = Provider<MemoryApi>((ref) {
  return MemoryApi(ref.read(apiClientProvider));
});

final skillApiProvider = Provider<SkillApi>((ref) {
  return SkillApi(ref.read(apiClientProvider));
});

final workflowApiProvider = Provider<WorkflowApi>((ref) {
  return WorkflowApi(ref.read(apiClientProvider));
});

final shizukuApiProvider = Provider<ShizukuApi>((ref) {
  return ShizukuApi(ref.read(apiClientProvider));
});
