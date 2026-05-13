import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('AgentRow')
class Agents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get role => text().withDefault(const Constant(''))();
  TextColumn get systemPrompt => text().withDefault(const Constant(''))();
  TextColumn get modelConfig => text().withDefault(const Constant(''))();
  TextColumn get memoryPolicy => text().withDefault(const Constant(''))();
  TextColumn get skillPolicy => text().withDefault(const Constant(''))();
  TextColumn get workflowPolicy => text().withDefault(const Constant(''))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ModelChannelRow')
class ModelChannels extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get baseUrl => text().withDefault(const Constant(''))();
  TextColumn get apiKeyRef => text().withDefault(const Constant(''))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  IntColumn get timeoutSeconds => integer().withDefault(const Constant(60))();
  IntColumn get maxRetries => integer().withDefault(const Constant(2))();
  TextColumn get headers => text().withDefault(const Constant(''))();
  TextColumn get extraBody => text().withDefault(const Constant(''))();
  TextColumn get disabledParams => text().withDefault(const Constant(''))();
  TextColumn get lastTestStatus => text().withDefault(const Constant(''))();
  TextColumn get lastTestMessage => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ModelCatalogRow')
class ModelCatalog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get channelId => integer().references(ModelChannels, #id)();
  TextColumn get providerModelId => text()();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get capabilities => text().withDefault(const Constant(''))();
  TextColumn get limits => text().withDefault(const Constant(''))();
  TextColumn get defaultParams => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant(''))();
  TextColumn get lastTestStatus => text().withDefault(const Constant(''))();
  TextColumn get lastTestMessage => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('MemoryEntryRow')
class MemoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get agentId => integer().references(Agents, #id)();
  TextColumn get level => text()();
  TextColumn get title => text()();
  TextColumn get filePath => text().withDefault(const Constant(''))();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  IntColumn get importance => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get source => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SkillRow')
class Skills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get type => text()();
  IntColumn get currentVersion => integer().withDefault(const Constant(1))();
  TextColumn get parametersSchema => text().withDefault(const Constant(''))();
  TextColumn get executionSteps => text().withDefault(const Constant(''))();
  TextColumn get permissionScope => text().withDefault(const Constant(''))();
  TextColumn get riskLevel => text().withDefault(const Constant('low'))();
  TextColumn get confirmPolicy => text().withDefault(const Constant('once'))();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant(''))();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SkillUsageRow')
class SkillUsage extends Table {
  IntColumn get skillId => integer().references(Skills, #id)();
  TextColumn get name => text()();
  TextColumn get purpose => text()();
  TextColumn get type => text()();
  TextColumn get riskLevel => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get agentScope => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {skillId};
}

@DataClassName('SkillVersionRow')
class SkillVersions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get skillId => integer().references(Skills, #id)();
  IntColumn get version => integer()();
  TextColumn get purpose => text().withDefault(const Constant(''))();
  TextColumn get parametersSchema => text().withDefault(const Constant(''))();
  TextColumn get executionSteps => text().withDefault(const Constant(''))();
  TextColumn get permissionScope => text().withDefault(const Constant(''))();
  TextColumn get riskLevel => text().withDefault(const Constant(''))();
  TextColumn get confirmPolicy => text().withDefault(const Constant(''))();
  TextColumn get changeReason => text().withDefault(const Constant(''))();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('WorkflowRow')
class Workflows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get triggerRule => text().withDefault(const Constant(''))();
  TextColumn get steps => text()();
  TextColumn get requiredConfirmations =>
      text().withDefault(const Constant(''))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ModelCallLogRow')
class ModelCallLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get agentId => integer().withDefault(const Constant(0))();
  IntColumn get channelId => integer().withDefault(const Constant(0))();
  IntColumn get modelId => integer().withDefault(const Constant(0))();
  TextColumn get request => text().withDefault(const Constant(''))();
  TextColumn get response => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant(''))();
  TextColumn get error => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ExecutionLogRow')
class ExecutionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get skillId => integer().withDefault(const Constant(0))();
  IntColumn get agentId => integer().withDefault(const Constant(0))();
  IntColumn get workflowId => integer().withDefault(const Constant(0))();
  TextColumn get capability => text().withDefault(const Constant(''))();
  TextColumn get params => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get output => text().withDefault(const Constant(''))();
  TextColumn get error => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get agentId => integer().references(Agents, #id)();
  TextColumn get title => text().withDefault(const Constant('新对话'))();
  TextColumn get messagesJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Agents,
    ModelChannels,
    ModelCatalog,
    MemoryEntries,
    Skills,
    SkillUsage,
    SkillVersions,
    Workflows,
    ModelCallLogs,
    ExecutionLogs,
    Sessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(executionLogs, executionLogs.agentId);
            await m.addColumn(executionLogs, executionLogs.workflowId);
          }
          if (from < 3) {
            await m.createTable(sessions);
          }
        },
      );

  Future<void> initialize() async {
    await customSelect('SELECT 1').getSingle();
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'zijinghua.sqlite',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationDocumentsDirectory,
    ),
  );
}
