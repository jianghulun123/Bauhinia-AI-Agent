import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../repositories/agent_repository.dart';
import '../repositories/channel_repository.dart';
import '../repositories/memory_repository.dart';
import '../repositories/model_repository.dart';
import '../repositories/session_repository.dart';
import '../repositories/skill_repository.dart';
import '../repositories/workflow_repository.dart';
import 'local/channel_service.dart';
import 'local/chat_runtime.dart';
import 'local/evolution_service.dart';
import 'local/model_adapter.dart';
import 'local/memory_service.dart';
import 'local/model_router.dart';
import 'local/model_service.dart';
import 'local/skill_service.dart';
import 'local/log_service.dart';
import 'local/workflow_service.dart';
import 'secure/secret_store.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

List<Override> appDatabaseOverrides(AppDatabase database) {
  return [appDatabaseProvider.overrideWithValue(database)];
}

final agentRepositoryProvider = Provider<AgentRepository>((ref) {
  return AgentRepository(ref.read(appDatabaseProvider));
});

final channelRepositoryProvider = Provider<ChannelRepository>((ref) {
  return ChannelRepository(ref.read(appDatabaseProvider));
});

final modelRepositoryProvider = Provider<ModelRepository>((ref) {
  return ModelRepository(ref.read(appDatabaseProvider));
});

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepository(ref.read(appDatabaseProvider));
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(ref.read(appDatabaseProvider));
});

final skillRepositoryProvider = Provider<SkillRepository>((ref) {
  return SkillRepository(ref.read(appDatabaseProvider));
});

final workflowRepositoryProvider = Provider<WorkflowRepository>((ref) {
  return WorkflowRepository(ref.read(appDatabaseProvider));
});

final secretStoreProvider = Provider<SecretStore>((ref) {
  return const SecretStore();
});

final modelAdapterProvider = Provider<ModelAdapter>((ref) {
  final adapter = ModelAdapter();
  ref.onDispose(adapter.dispose);
  return adapter;
});

final channelServiceProvider = Provider<ChannelService>((ref) {
  return ChannelService(
    ref.read(channelRepositoryProvider),
    ref.read(modelRepositoryProvider),
    ref.read(secretStoreProvider),
    ref.read(modelAdapterProvider),
  );
});

final modelServiceProvider = Provider<ModelService>((ref) {
  return ModelService(
    ref.read(modelRepositoryProvider),
    ref.read(channelRepositoryProvider),
    ref.read(secretStoreProvider),
    ref.read(modelAdapterProvider),
  );
});

final modelRouterProvider = Provider<ModelRouter>((ref) {
  return ModelRouter(
    ref.read(channelRepositoryProvider),
    ref.read(modelRepositoryProvider),
    ref.read(secretStoreProvider),
  );
});

final memoryServiceProvider = Provider<MemoryService>((ref) {
  return MemoryService(ref.read(memoryRepositoryProvider));
});

final skillServiceProvider = Provider<SkillService>((ref) {
  return SkillService(
    ref.read(appDatabaseProvider),
    ref.read(skillRepositoryProvider),
  );
});

final workflowServiceProvider = Provider<WorkflowService>((ref) {
  return WorkflowService(
    ref.read(workflowRepositoryProvider),
    ref.read(skillServiceProvider),
  );
});

final evolutionServiceProvider = Provider<EvolutionService>((ref) {
  return EvolutionService(
    ref.read(appDatabaseProvider),
    ref.read(skillRepositoryProvider),
    ref.read(memoryRepositoryProvider),
  );
});

final logServiceProvider = Provider<LogService>((ref) => LogService());

final chatRuntimeProvider = Provider<ChatRuntime>((ref) {
  return ChatRuntime(
    ref.read(appDatabaseProvider),
    ref.read(agentRepositoryProvider),
    ref.read(modelRouterProvider),
    ref.read(modelAdapterProvider),
    ref.read(memoryServiceProvider),
    ref.read(skillServiceProvider),
    ref.read(logServiceProvider),
  );
});
