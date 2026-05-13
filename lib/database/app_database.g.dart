// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AgentsTable extends Agents with TableInfo<$AgentsTable, AgentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _systemPromptMeta =
      const VerificationMeta('systemPrompt');
  @override
  late final GeneratedColumn<String> systemPrompt = GeneratedColumn<String>(
      'system_prompt', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _modelConfigMeta =
      const VerificationMeta('modelConfig');
  @override
  late final GeneratedColumn<String> modelConfig = GeneratedColumn<String>(
      'model_config', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _memoryPolicyMeta =
      const VerificationMeta('memoryPolicy');
  @override
  late final GeneratedColumn<String> memoryPolicy = GeneratedColumn<String>(
      'memory_policy', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _skillPolicyMeta =
      const VerificationMeta('skillPolicy');
  @override
  late final GeneratedColumn<String> skillPolicy = GeneratedColumn<String>(
      'skill_policy', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _workflowPolicyMeta =
      const VerificationMeta('workflowPolicy');
  @override
  late final GeneratedColumn<String> workflowPolicy = GeneratedColumn<String>(
      'workflow_policy', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        description,
        role,
        systemPrompt,
        modelConfig,
        memoryPolicy,
        skillPolicy,
        workflowPolicy,
        enabled,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agents';
  @override
  VerificationContext validateIntegrity(Insertable<AgentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    }
    if (data.containsKey('system_prompt')) {
      context.handle(
          _systemPromptMeta,
          systemPrompt.isAcceptableOrUnknown(
              data['system_prompt']!, _systemPromptMeta));
    }
    if (data.containsKey('model_config')) {
      context.handle(
          _modelConfigMeta,
          modelConfig.isAcceptableOrUnknown(
              data['model_config']!, _modelConfigMeta));
    }
    if (data.containsKey('memory_policy')) {
      context.handle(
          _memoryPolicyMeta,
          memoryPolicy.isAcceptableOrUnknown(
              data['memory_policy']!, _memoryPolicyMeta));
    }
    if (data.containsKey('skill_policy')) {
      context.handle(
          _skillPolicyMeta,
          skillPolicy.isAcceptableOrUnknown(
              data['skill_policy']!, _skillPolicyMeta));
    }
    if (data.containsKey('workflow_policy')) {
      context.handle(
          _workflowPolicyMeta,
          workflowPolicy.isAcceptableOrUnknown(
              data['workflow_policy']!, _workflowPolicyMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      systemPrompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}system_prompt'])!,
      modelConfig: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}model_config'])!,
      memoryPolicy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memory_policy'])!,
      skillPolicy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}skill_policy'])!,
      workflowPolicy: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}workflow_policy'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AgentsTable createAlias(String alias) {
    return $AgentsTable(attachedDatabase, alias);
  }
}

class AgentRow extends DataClass implements Insertable<AgentRow> {
  final int id;
  final String name;
  final String description;
  final String role;
  final String systemPrompt;
  final String modelConfig;
  final String memoryPolicy;
  final String skillPolicy;
  final String workflowPolicy;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AgentRow(
      {required this.id,
      required this.name,
      required this.description,
      required this.role,
      required this.systemPrompt,
      required this.modelConfig,
      required this.memoryPolicy,
      required this.skillPolicy,
      required this.workflowPolicy,
      required this.enabled,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['role'] = Variable<String>(role);
    map['system_prompt'] = Variable<String>(systemPrompt);
    map['model_config'] = Variable<String>(modelConfig);
    map['memory_policy'] = Variable<String>(memoryPolicy);
    map['skill_policy'] = Variable<String>(skillPolicy);
    map['workflow_policy'] = Variable<String>(workflowPolicy);
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AgentsCompanion toCompanion(bool nullToAbsent) {
    return AgentsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      role: Value(role),
      systemPrompt: Value(systemPrompt),
      modelConfig: Value(modelConfig),
      memoryPolicy: Value(memoryPolicy),
      skillPolicy: Value(skillPolicy),
      workflowPolicy: Value(workflowPolicy),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AgentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      role: serializer.fromJson<String>(json['role']),
      systemPrompt: serializer.fromJson<String>(json['systemPrompt']),
      modelConfig: serializer.fromJson<String>(json['modelConfig']),
      memoryPolicy: serializer.fromJson<String>(json['memoryPolicy']),
      skillPolicy: serializer.fromJson<String>(json['skillPolicy']),
      workflowPolicy: serializer.fromJson<String>(json['workflowPolicy']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'role': serializer.toJson<String>(role),
      'systemPrompt': serializer.toJson<String>(systemPrompt),
      'modelConfig': serializer.toJson<String>(modelConfig),
      'memoryPolicy': serializer.toJson<String>(memoryPolicy),
      'skillPolicy': serializer.toJson<String>(skillPolicy),
      'workflowPolicy': serializer.toJson<String>(workflowPolicy),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AgentRow copyWith(
          {int? id,
          String? name,
          String? description,
          String? role,
          String? systemPrompt,
          String? modelConfig,
          String? memoryPolicy,
          String? skillPolicy,
          String? workflowPolicy,
          bool? enabled,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      AgentRow(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        role: role ?? this.role,
        systemPrompt: systemPrompt ?? this.systemPrompt,
        modelConfig: modelConfig ?? this.modelConfig,
        memoryPolicy: memoryPolicy ?? this.memoryPolicy,
        skillPolicy: skillPolicy ?? this.skillPolicy,
        workflowPolicy: workflowPolicy ?? this.workflowPolicy,
        enabled: enabled ?? this.enabled,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AgentRow copyWithCompanion(AgentsCompanion data) {
    return AgentRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      role: data.role.present ? data.role.value : this.role,
      systemPrompt: data.systemPrompt.present
          ? data.systemPrompt.value
          : this.systemPrompt,
      modelConfig:
          data.modelConfig.present ? data.modelConfig.value : this.modelConfig,
      memoryPolicy: data.memoryPolicy.present
          ? data.memoryPolicy.value
          : this.memoryPolicy,
      skillPolicy:
          data.skillPolicy.present ? data.skillPolicy.value : this.skillPolicy,
      workflowPolicy: data.workflowPolicy.present
          ? data.workflowPolicy.value
          : this.workflowPolicy,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('role: $role, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('modelConfig: $modelConfig, ')
          ..write('memoryPolicy: $memoryPolicy, ')
          ..write('skillPolicy: $skillPolicy, ')
          ..write('workflowPolicy: $workflowPolicy, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      description,
      role,
      systemPrompt,
      modelConfig,
      memoryPolicy,
      skillPolicy,
      workflowPolicy,
      enabled,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.role == this.role &&
          other.systemPrompt == this.systemPrompt &&
          other.modelConfig == this.modelConfig &&
          other.memoryPolicy == this.memoryPolicy &&
          other.skillPolicy == this.skillPolicy &&
          other.workflowPolicy == this.workflowPolicy &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AgentsCompanion extends UpdateCompanion<AgentRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> role;
  final Value<String> systemPrompt;
  final Value<String> modelConfig;
  final Value<String> memoryPolicy;
  final Value<String> skillPolicy;
  final Value<String> workflowPolicy;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AgentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.role = const Value.absent(),
    this.systemPrompt = const Value.absent(),
    this.modelConfig = const Value.absent(),
    this.memoryPolicy = const Value.absent(),
    this.skillPolicy = const Value.absent(),
    this.workflowPolicy = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AgentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.role = const Value.absent(),
    this.systemPrompt = const Value.absent(),
    this.modelConfig = const Value.absent(),
    this.memoryPolicy = const Value.absent(),
    this.skillPolicy = const Value.absent(),
    this.workflowPolicy = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<AgentRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? role,
    Expression<String>? systemPrompt,
    Expression<String>? modelConfig,
    Expression<String>? memoryPolicy,
    Expression<String>? skillPolicy,
    Expression<String>? workflowPolicy,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (role != null) 'role': role,
      if (systemPrompt != null) 'system_prompt': systemPrompt,
      if (modelConfig != null) 'model_config': modelConfig,
      if (memoryPolicy != null) 'memory_policy': memoryPolicy,
      if (skillPolicy != null) 'skill_policy': skillPolicy,
      if (workflowPolicy != null) 'workflow_policy': workflowPolicy,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AgentsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? description,
      Value<String>? role,
      Value<String>? systemPrompt,
      Value<String>? modelConfig,
      Value<String>? memoryPolicy,
      Value<String>? skillPolicy,
      Value<String>? workflowPolicy,
      Value<bool>? enabled,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return AgentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      role: role ?? this.role,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      modelConfig: modelConfig ?? this.modelConfig,
      memoryPolicy: memoryPolicy ?? this.memoryPolicy,
      skillPolicy: skillPolicy ?? this.skillPolicy,
      workflowPolicy: workflowPolicy ?? this.workflowPolicy,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (systemPrompt.present) {
      map['system_prompt'] = Variable<String>(systemPrompt.value);
    }
    if (modelConfig.present) {
      map['model_config'] = Variable<String>(modelConfig.value);
    }
    if (memoryPolicy.present) {
      map['memory_policy'] = Variable<String>(memoryPolicy.value);
    }
    if (skillPolicy.present) {
      map['skill_policy'] = Variable<String>(skillPolicy.value);
    }
    if (workflowPolicy.present) {
      map['workflow_policy'] = Variable<String>(workflowPolicy.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('role: $role, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('modelConfig: $modelConfig, ')
          ..write('memoryPolicy: $memoryPolicy, ')
          ..write('skillPolicy: $skillPolicy, ')
          ..write('workflowPolicy: $workflowPolicy, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ModelChannelsTable extends ModelChannels
    with TableInfo<$ModelChannelsTable, ModelChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseUrlMeta =
      const VerificationMeta('baseUrl');
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
      'base_url', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _apiKeyRefMeta =
      const VerificationMeta('apiKeyRef');
  @override
  late final GeneratedColumn<String> apiKeyRef = GeneratedColumn<String>(
      'api_key_ref', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _timeoutSecondsMeta =
      const VerificationMeta('timeoutSeconds');
  @override
  late final GeneratedColumn<int> timeoutSeconds = GeneratedColumn<int>(
      'timeout_seconds', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(60));
  static const VerificationMeta _maxRetriesMeta =
      const VerificationMeta('maxRetries');
  @override
  late final GeneratedColumn<int> maxRetries = GeneratedColumn<int>(
      'max_retries', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(2));
  static const VerificationMeta _headersMeta =
      const VerificationMeta('headers');
  @override
  late final GeneratedColumn<String> headers = GeneratedColumn<String>(
      'headers', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _extraBodyMeta =
      const VerificationMeta('extraBody');
  @override
  late final GeneratedColumn<String> extraBody = GeneratedColumn<String>(
      'extra_body', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _disabledParamsMeta =
      const VerificationMeta('disabledParams');
  @override
  late final GeneratedColumn<String> disabledParams = GeneratedColumn<String>(
      'disabled_params', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lastTestStatusMeta =
      const VerificationMeta('lastTestStatus');
  @override
  late final GeneratedColumn<String> lastTestStatus = GeneratedColumn<String>(
      'last_test_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lastTestMessageMeta =
      const VerificationMeta('lastTestMessage');
  @override
  late final GeneratedColumn<String> lastTestMessage = GeneratedColumn<String>(
      'last_test_message', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        type,
        baseUrl,
        apiKeyRef,
        enabled,
        priority,
        timeoutSeconds,
        maxRetries,
        headers,
        extraBody,
        disabledParams,
        lastTestStatus,
        lastTestMessage,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_channels';
  @override
  VerificationContext validateIntegrity(Insertable<ModelChannelRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(_baseUrlMeta,
          baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta));
    }
    if (data.containsKey('api_key_ref')) {
      context.handle(
          _apiKeyRefMeta,
          apiKeyRef.isAcceptableOrUnknown(
              data['api_key_ref']!, _apiKeyRefMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('timeout_seconds')) {
      context.handle(
          _timeoutSecondsMeta,
          timeoutSeconds.isAcceptableOrUnknown(
              data['timeout_seconds']!, _timeoutSecondsMeta));
    }
    if (data.containsKey('max_retries')) {
      context.handle(
          _maxRetriesMeta,
          maxRetries.isAcceptableOrUnknown(
              data['max_retries']!, _maxRetriesMeta));
    }
    if (data.containsKey('headers')) {
      context.handle(_headersMeta,
          headers.isAcceptableOrUnknown(data['headers']!, _headersMeta));
    }
    if (data.containsKey('extra_body')) {
      context.handle(_extraBodyMeta,
          extraBody.isAcceptableOrUnknown(data['extra_body']!, _extraBodyMeta));
    }
    if (data.containsKey('disabled_params')) {
      context.handle(
          _disabledParamsMeta,
          disabledParams.isAcceptableOrUnknown(
              data['disabled_params']!, _disabledParamsMeta));
    }
    if (data.containsKey('last_test_status')) {
      context.handle(
          _lastTestStatusMeta,
          lastTestStatus.isAcceptableOrUnknown(
              data['last_test_status']!, _lastTestStatusMeta));
    }
    if (data.containsKey('last_test_message')) {
      context.handle(
          _lastTestMessageMeta,
          lastTestMessage.isAcceptableOrUnknown(
              data['last_test_message']!, _lastTestMessageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelChannelRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      baseUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_url'])!,
      apiKeyRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}api_key_ref'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      timeoutSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timeout_seconds'])!,
      maxRetries: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_retries'])!,
      headers: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}headers'])!,
      extraBody: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}extra_body'])!,
      disabledParams: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}disabled_params'])!,
      lastTestStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_test_status'])!,
      lastTestMessage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_test_message'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ModelChannelsTable createAlias(String alias) {
    return $ModelChannelsTable(attachedDatabase, alias);
  }
}

class ModelChannelRow extends DataClass implements Insertable<ModelChannelRow> {
  final int id;
  final String name;
  final String type;
  final String baseUrl;
  final String apiKeyRef;
  final bool enabled;
  final int priority;
  final int timeoutSeconds;
  final int maxRetries;
  final String headers;
  final String extraBody;
  final String disabledParams;
  final String lastTestStatus;
  final String lastTestMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ModelChannelRow(
      {required this.id,
      required this.name,
      required this.type,
      required this.baseUrl,
      required this.apiKeyRef,
      required this.enabled,
      required this.priority,
      required this.timeoutSeconds,
      required this.maxRetries,
      required this.headers,
      required this.extraBody,
      required this.disabledParams,
      required this.lastTestStatus,
      required this.lastTestMessage,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['base_url'] = Variable<String>(baseUrl);
    map['api_key_ref'] = Variable<String>(apiKeyRef);
    map['enabled'] = Variable<bool>(enabled);
    map['priority'] = Variable<int>(priority);
    map['timeout_seconds'] = Variable<int>(timeoutSeconds);
    map['max_retries'] = Variable<int>(maxRetries);
    map['headers'] = Variable<String>(headers);
    map['extra_body'] = Variable<String>(extraBody);
    map['disabled_params'] = Variable<String>(disabledParams);
    map['last_test_status'] = Variable<String>(lastTestStatus);
    map['last_test_message'] = Variable<String>(lastTestMessage);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ModelChannelsCompanion toCompanion(bool nullToAbsent) {
    return ModelChannelsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      baseUrl: Value(baseUrl),
      apiKeyRef: Value(apiKeyRef),
      enabled: Value(enabled),
      priority: Value(priority),
      timeoutSeconds: Value(timeoutSeconds),
      maxRetries: Value(maxRetries),
      headers: Value(headers),
      extraBody: Value(extraBody),
      disabledParams: Value(disabledParams),
      lastTestStatus: Value(lastTestStatus),
      lastTestMessage: Value(lastTestMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ModelChannelRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelChannelRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      apiKeyRef: serializer.fromJson<String>(json['apiKeyRef']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      priority: serializer.fromJson<int>(json['priority']),
      timeoutSeconds: serializer.fromJson<int>(json['timeoutSeconds']),
      maxRetries: serializer.fromJson<int>(json['maxRetries']),
      headers: serializer.fromJson<String>(json['headers']),
      extraBody: serializer.fromJson<String>(json['extraBody']),
      disabledParams: serializer.fromJson<String>(json['disabledParams']),
      lastTestStatus: serializer.fromJson<String>(json['lastTestStatus']),
      lastTestMessage: serializer.fromJson<String>(json['lastTestMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'apiKeyRef': serializer.toJson<String>(apiKeyRef),
      'enabled': serializer.toJson<bool>(enabled),
      'priority': serializer.toJson<int>(priority),
      'timeoutSeconds': serializer.toJson<int>(timeoutSeconds),
      'maxRetries': serializer.toJson<int>(maxRetries),
      'headers': serializer.toJson<String>(headers),
      'extraBody': serializer.toJson<String>(extraBody),
      'disabledParams': serializer.toJson<String>(disabledParams),
      'lastTestStatus': serializer.toJson<String>(lastTestStatus),
      'lastTestMessage': serializer.toJson<String>(lastTestMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ModelChannelRow copyWith(
          {int? id,
          String? name,
          String? type,
          String? baseUrl,
          String? apiKeyRef,
          bool? enabled,
          int? priority,
          int? timeoutSeconds,
          int? maxRetries,
          String? headers,
          String? extraBody,
          String? disabledParams,
          String? lastTestStatus,
          String? lastTestMessage,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ModelChannelRow(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        baseUrl: baseUrl ?? this.baseUrl,
        apiKeyRef: apiKeyRef ?? this.apiKeyRef,
        enabled: enabled ?? this.enabled,
        priority: priority ?? this.priority,
        timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
        maxRetries: maxRetries ?? this.maxRetries,
        headers: headers ?? this.headers,
        extraBody: extraBody ?? this.extraBody,
        disabledParams: disabledParams ?? this.disabledParams,
        lastTestStatus: lastTestStatus ?? this.lastTestStatus,
        lastTestMessage: lastTestMessage ?? this.lastTestMessage,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ModelChannelRow copyWithCompanion(ModelChannelsCompanion data) {
    return ModelChannelRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      apiKeyRef: data.apiKeyRef.present ? data.apiKeyRef.value : this.apiKeyRef,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      priority: data.priority.present ? data.priority.value : this.priority,
      timeoutSeconds: data.timeoutSeconds.present
          ? data.timeoutSeconds.value
          : this.timeoutSeconds,
      maxRetries:
          data.maxRetries.present ? data.maxRetries.value : this.maxRetries,
      headers: data.headers.present ? data.headers.value : this.headers,
      extraBody: data.extraBody.present ? data.extraBody.value : this.extraBody,
      disabledParams: data.disabledParams.present
          ? data.disabledParams.value
          : this.disabledParams,
      lastTestStatus: data.lastTestStatus.present
          ? data.lastTestStatus.value
          : this.lastTestStatus,
      lastTestMessage: data.lastTestMessage.present
          ? data.lastTestMessage.value
          : this.lastTestMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelChannelRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('apiKeyRef: $apiKeyRef, ')
          ..write('enabled: $enabled, ')
          ..write('priority: $priority, ')
          ..write('timeoutSeconds: $timeoutSeconds, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('headers: $headers, ')
          ..write('extraBody: $extraBody, ')
          ..write('disabledParams: $disabledParams, ')
          ..write('lastTestStatus: $lastTestStatus, ')
          ..write('lastTestMessage: $lastTestMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      type,
      baseUrl,
      apiKeyRef,
      enabled,
      priority,
      timeoutSeconds,
      maxRetries,
      headers,
      extraBody,
      disabledParams,
      lastTestStatus,
      lastTestMessage,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelChannelRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.baseUrl == this.baseUrl &&
          other.apiKeyRef == this.apiKeyRef &&
          other.enabled == this.enabled &&
          other.priority == this.priority &&
          other.timeoutSeconds == this.timeoutSeconds &&
          other.maxRetries == this.maxRetries &&
          other.headers == this.headers &&
          other.extraBody == this.extraBody &&
          other.disabledParams == this.disabledParams &&
          other.lastTestStatus == this.lastTestStatus &&
          other.lastTestMessage == this.lastTestMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ModelChannelsCompanion extends UpdateCompanion<ModelChannelRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> baseUrl;
  final Value<String> apiKeyRef;
  final Value<bool> enabled;
  final Value<int> priority;
  final Value<int> timeoutSeconds;
  final Value<int> maxRetries;
  final Value<String> headers;
  final Value<String> extraBody;
  final Value<String> disabledParams;
  final Value<String> lastTestStatus;
  final Value<String> lastTestMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ModelChannelsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.apiKeyRef = const Value.absent(),
    this.enabled = const Value.absent(),
    this.priority = const Value.absent(),
    this.timeoutSeconds = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.headers = const Value.absent(),
    this.extraBody = const Value.absent(),
    this.disabledParams = const Value.absent(),
    this.lastTestStatus = const Value.absent(),
    this.lastTestMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ModelChannelsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    this.baseUrl = const Value.absent(),
    this.apiKeyRef = const Value.absent(),
    this.enabled = const Value.absent(),
    this.priority = const Value.absent(),
    this.timeoutSeconds = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.headers = const Value.absent(),
    this.extraBody = const Value.absent(),
    this.disabledParams = const Value.absent(),
    this.lastTestStatus = const Value.absent(),
    this.lastTestMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        type = Value(type);
  static Insertable<ModelChannelRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? baseUrl,
    Expression<String>? apiKeyRef,
    Expression<bool>? enabled,
    Expression<int>? priority,
    Expression<int>? timeoutSeconds,
    Expression<int>? maxRetries,
    Expression<String>? headers,
    Expression<String>? extraBody,
    Expression<String>? disabledParams,
    Expression<String>? lastTestStatus,
    Expression<String>? lastTestMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (baseUrl != null) 'base_url': baseUrl,
      if (apiKeyRef != null) 'api_key_ref': apiKeyRef,
      if (enabled != null) 'enabled': enabled,
      if (priority != null) 'priority': priority,
      if (timeoutSeconds != null) 'timeout_seconds': timeoutSeconds,
      if (maxRetries != null) 'max_retries': maxRetries,
      if (headers != null) 'headers': headers,
      if (extraBody != null) 'extra_body': extraBody,
      if (disabledParams != null) 'disabled_params': disabledParams,
      if (lastTestStatus != null) 'last_test_status': lastTestStatus,
      if (lastTestMessage != null) 'last_test_message': lastTestMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ModelChannelsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? type,
      Value<String>? baseUrl,
      Value<String>? apiKeyRef,
      Value<bool>? enabled,
      Value<int>? priority,
      Value<int>? timeoutSeconds,
      Value<int>? maxRetries,
      Value<String>? headers,
      Value<String>? extraBody,
      Value<String>? disabledParams,
      Value<String>? lastTestStatus,
      Value<String>? lastTestMessage,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ModelChannelsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKeyRef: apiKeyRef ?? this.apiKeyRef,
      enabled: enabled ?? this.enabled,
      priority: priority ?? this.priority,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      maxRetries: maxRetries ?? this.maxRetries,
      headers: headers ?? this.headers,
      extraBody: extraBody ?? this.extraBody,
      disabledParams: disabledParams ?? this.disabledParams,
      lastTestStatus: lastTestStatus ?? this.lastTestStatus,
      lastTestMessage: lastTestMessage ?? this.lastTestMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (apiKeyRef.present) {
      map['api_key_ref'] = Variable<String>(apiKeyRef.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (timeoutSeconds.present) {
      map['timeout_seconds'] = Variable<int>(timeoutSeconds.value);
    }
    if (maxRetries.present) {
      map['max_retries'] = Variable<int>(maxRetries.value);
    }
    if (headers.present) {
      map['headers'] = Variable<String>(headers.value);
    }
    if (extraBody.present) {
      map['extra_body'] = Variable<String>(extraBody.value);
    }
    if (disabledParams.present) {
      map['disabled_params'] = Variable<String>(disabledParams.value);
    }
    if (lastTestStatus.present) {
      map['last_test_status'] = Variable<String>(lastTestStatus.value);
    }
    if (lastTestMessage.present) {
      map['last_test_message'] = Variable<String>(lastTestMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelChannelsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('apiKeyRef: $apiKeyRef, ')
          ..write('enabled: $enabled, ')
          ..write('priority: $priority, ')
          ..write('timeoutSeconds: $timeoutSeconds, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('headers: $headers, ')
          ..write('extraBody: $extraBody, ')
          ..write('disabledParams: $disabledParams, ')
          ..write('lastTestStatus: $lastTestStatus, ')
          ..write('lastTestMessage: $lastTestMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ModelCatalogTable extends ModelCatalog
    with TableInfo<$ModelCatalogTable, ModelCatalogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelCatalogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _channelIdMeta =
      const VerificationMeta('channelId');
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
      'channel_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES model_channels (id)'));
  static const VerificationMeta _providerModelIdMeta =
      const VerificationMeta('providerModelId');
  @override
  late final GeneratedColumn<String> providerModelId = GeneratedColumn<String>(
      'provider_model_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _capabilitiesMeta =
      const VerificationMeta('capabilities');
  @override
  late final GeneratedColumn<String> capabilities = GeneratedColumn<String>(
      'capabilities', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _limitsMeta = const VerificationMeta('limits');
  @override
  late final GeneratedColumn<String> limits = GeneratedColumn<String>(
      'limits', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _defaultParamsMeta =
      const VerificationMeta('defaultParams');
  @override
  late final GeneratedColumn<String> defaultParams = GeneratedColumn<String>(
      'default_params', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lastTestStatusMeta =
      const VerificationMeta('lastTestStatus');
  @override
  late final GeneratedColumn<String> lastTestStatus = GeneratedColumn<String>(
      'last_test_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lastTestMessageMeta =
      const VerificationMeta('lastTestMessage');
  @override
  late final GeneratedColumn<String> lastTestMessage = GeneratedColumn<String>(
      'last_test_message', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        channelId,
        providerModelId,
        displayName,
        enabled,
        capabilities,
        limits,
        defaultParams,
        source,
        lastTestStatus,
        lastTestMessage,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_catalog';
  @override
  VerificationContext validateIntegrity(Insertable<ModelCatalogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(_channelIdMeta,
          channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta));
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('provider_model_id')) {
      context.handle(
          _providerModelIdMeta,
          providerModelId.isAcceptableOrUnknown(
              data['provider_model_id']!, _providerModelIdMeta));
    } else if (isInserting) {
      context.missing(_providerModelIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('capabilities')) {
      context.handle(
          _capabilitiesMeta,
          capabilities.isAcceptableOrUnknown(
              data['capabilities']!, _capabilitiesMeta));
    }
    if (data.containsKey('limits')) {
      context.handle(_limitsMeta,
          limits.isAcceptableOrUnknown(data['limits']!, _limitsMeta));
    }
    if (data.containsKey('default_params')) {
      context.handle(
          _defaultParamsMeta,
          defaultParams.isAcceptableOrUnknown(
              data['default_params']!, _defaultParamsMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('last_test_status')) {
      context.handle(
          _lastTestStatusMeta,
          lastTestStatus.isAcceptableOrUnknown(
              data['last_test_status']!, _lastTestStatusMeta));
    }
    if (data.containsKey('last_test_message')) {
      context.handle(
          _lastTestMessageMeta,
          lastTestMessage.isAcceptableOrUnknown(
              data['last_test_message']!, _lastTestMessageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelCatalogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelCatalogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      channelId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}channel_id'])!,
      providerModelId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}provider_model_id'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      capabilities: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!,
      limits: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}limits'])!,
      defaultParams: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_params'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      lastTestStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_test_status'])!,
      lastTestMessage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_test_message'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ModelCatalogTable createAlias(String alias) {
    return $ModelCatalogTable(attachedDatabase, alias);
  }
}

class ModelCatalogRow extends DataClass implements Insertable<ModelCatalogRow> {
  final int id;
  final int channelId;
  final String providerModelId;
  final String displayName;
  final bool enabled;
  final String capabilities;
  final String limits;
  final String defaultParams;
  final String source;
  final String lastTestStatus;
  final String lastTestMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ModelCatalogRow(
      {required this.id,
      required this.channelId,
      required this.providerModelId,
      required this.displayName,
      required this.enabled,
      required this.capabilities,
      required this.limits,
      required this.defaultParams,
      required this.source,
      required this.lastTestStatus,
      required this.lastTestMessage,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['channel_id'] = Variable<int>(channelId);
    map['provider_model_id'] = Variable<String>(providerModelId);
    map['display_name'] = Variable<String>(displayName);
    map['enabled'] = Variable<bool>(enabled);
    map['capabilities'] = Variable<String>(capabilities);
    map['limits'] = Variable<String>(limits);
    map['default_params'] = Variable<String>(defaultParams);
    map['source'] = Variable<String>(source);
    map['last_test_status'] = Variable<String>(lastTestStatus);
    map['last_test_message'] = Variable<String>(lastTestMessage);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ModelCatalogCompanion toCompanion(bool nullToAbsent) {
    return ModelCatalogCompanion(
      id: Value(id),
      channelId: Value(channelId),
      providerModelId: Value(providerModelId),
      displayName: Value(displayName),
      enabled: Value(enabled),
      capabilities: Value(capabilities),
      limits: Value(limits),
      defaultParams: Value(defaultParams),
      source: Value(source),
      lastTestStatus: Value(lastTestStatus),
      lastTestMessage: Value(lastTestMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ModelCatalogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelCatalogRow(
      id: serializer.fromJson<int>(json['id']),
      channelId: serializer.fromJson<int>(json['channelId']),
      providerModelId: serializer.fromJson<String>(json['providerModelId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      capabilities: serializer.fromJson<String>(json['capabilities']),
      limits: serializer.fromJson<String>(json['limits']),
      defaultParams: serializer.fromJson<String>(json['defaultParams']),
      source: serializer.fromJson<String>(json['source']),
      lastTestStatus: serializer.fromJson<String>(json['lastTestStatus']),
      lastTestMessage: serializer.fromJson<String>(json['lastTestMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'channelId': serializer.toJson<int>(channelId),
      'providerModelId': serializer.toJson<String>(providerModelId),
      'displayName': serializer.toJson<String>(displayName),
      'enabled': serializer.toJson<bool>(enabled),
      'capabilities': serializer.toJson<String>(capabilities),
      'limits': serializer.toJson<String>(limits),
      'defaultParams': serializer.toJson<String>(defaultParams),
      'source': serializer.toJson<String>(source),
      'lastTestStatus': serializer.toJson<String>(lastTestStatus),
      'lastTestMessage': serializer.toJson<String>(lastTestMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ModelCatalogRow copyWith(
          {int? id,
          int? channelId,
          String? providerModelId,
          String? displayName,
          bool? enabled,
          String? capabilities,
          String? limits,
          String? defaultParams,
          String? source,
          String? lastTestStatus,
          String? lastTestMessage,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ModelCatalogRow(
        id: id ?? this.id,
        channelId: channelId ?? this.channelId,
        providerModelId: providerModelId ?? this.providerModelId,
        displayName: displayName ?? this.displayName,
        enabled: enabled ?? this.enabled,
        capabilities: capabilities ?? this.capabilities,
        limits: limits ?? this.limits,
        defaultParams: defaultParams ?? this.defaultParams,
        source: source ?? this.source,
        lastTestStatus: lastTestStatus ?? this.lastTestStatus,
        lastTestMessage: lastTestMessage ?? this.lastTestMessage,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ModelCatalogRow copyWithCompanion(ModelCatalogCompanion data) {
    return ModelCatalogRow(
      id: data.id.present ? data.id.value : this.id,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      providerModelId: data.providerModelId.present
          ? data.providerModelId.value
          : this.providerModelId,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
      limits: data.limits.present ? data.limits.value : this.limits,
      defaultParams: data.defaultParams.present
          ? data.defaultParams.value
          : this.defaultParams,
      source: data.source.present ? data.source.value : this.source,
      lastTestStatus: data.lastTestStatus.present
          ? data.lastTestStatus.value
          : this.lastTestStatus,
      lastTestMessage: data.lastTestMessage.present
          ? data.lastTestMessage.value
          : this.lastTestMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelCatalogRow(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('providerModelId: $providerModelId, ')
          ..write('displayName: $displayName, ')
          ..write('enabled: $enabled, ')
          ..write('capabilities: $capabilities, ')
          ..write('limits: $limits, ')
          ..write('defaultParams: $defaultParams, ')
          ..write('source: $source, ')
          ..write('lastTestStatus: $lastTestStatus, ')
          ..write('lastTestMessage: $lastTestMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      channelId,
      providerModelId,
      displayName,
      enabled,
      capabilities,
      limits,
      defaultParams,
      source,
      lastTestStatus,
      lastTestMessage,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelCatalogRow &&
          other.id == this.id &&
          other.channelId == this.channelId &&
          other.providerModelId == this.providerModelId &&
          other.displayName == this.displayName &&
          other.enabled == this.enabled &&
          other.capabilities == this.capabilities &&
          other.limits == this.limits &&
          other.defaultParams == this.defaultParams &&
          other.source == this.source &&
          other.lastTestStatus == this.lastTestStatus &&
          other.lastTestMessage == this.lastTestMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ModelCatalogCompanion extends UpdateCompanion<ModelCatalogRow> {
  final Value<int> id;
  final Value<int> channelId;
  final Value<String> providerModelId;
  final Value<String> displayName;
  final Value<bool> enabled;
  final Value<String> capabilities;
  final Value<String> limits;
  final Value<String> defaultParams;
  final Value<String> source;
  final Value<String> lastTestStatus;
  final Value<String> lastTestMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ModelCatalogCompanion({
    this.id = const Value.absent(),
    this.channelId = const Value.absent(),
    this.providerModelId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.enabled = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.limits = const Value.absent(),
    this.defaultParams = const Value.absent(),
    this.source = const Value.absent(),
    this.lastTestStatus = const Value.absent(),
    this.lastTestMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ModelCatalogCompanion.insert({
    this.id = const Value.absent(),
    required int channelId,
    required String providerModelId,
    this.displayName = const Value.absent(),
    this.enabled = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.limits = const Value.absent(),
    this.defaultParams = const Value.absent(),
    this.source = const Value.absent(),
    this.lastTestStatus = const Value.absent(),
    this.lastTestMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : channelId = Value(channelId),
        providerModelId = Value(providerModelId);
  static Insertable<ModelCatalogRow> custom({
    Expression<int>? id,
    Expression<int>? channelId,
    Expression<String>? providerModelId,
    Expression<String>? displayName,
    Expression<bool>? enabled,
    Expression<String>? capabilities,
    Expression<String>? limits,
    Expression<String>? defaultParams,
    Expression<String>? source,
    Expression<String>? lastTestStatus,
    Expression<String>? lastTestMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (channelId != null) 'channel_id': channelId,
      if (providerModelId != null) 'provider_model_id': providerModelId,
      if (displayName != null) 'display_name': displayName,
      if (enabled != null) 'enabled': enabled,
      if (capabilities != null) 'capabilities': capabilities,
      if (limits != null) 'limits': limits,
      if (defaultParams != null) 'default_params': defaultParams,
      if (source != null) 'source': source,
      if (lastTestStatus != null) 'last_test_status': lastTestStatus,
      if (lastTestMessage != null) 'last_test_message': lastTestMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ModelCatalogCompanion copyWith(
      {Value<int>? id,
      Value<int>? channelId,
      Value<String>? providerModelId,
      Value<String>? displayName,
      Value<bool>? enabled,
      Value<String>? capabilities,
      Value<String>? limits,
      Value<String>? defaultParams,
      Value<String>? source,
      Value<String>? lastTestStatus,
      Value<String>? lastTestMessage,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ModelCatalogCompanion(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      providerModelId: providerModelId ?? this.providerModelId,
      displayName: displayName ?? this.displayName,
      enabled: enabled ?? this.enabled,
      capabilities: capabilities ?? this.capabilities,
      limits: limits ?? this.limits,
      defaultParams: defaultParams ?? this.defaultParams,
      source: source ?? this.source,
      lastTestStatus: lastTestStatus ?? this.lastTestStatus,
      lastTestMessage: lastTestMessage ?? this.lastTestMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (providerModelId.present) {
      map['provider_model_id'] = Variable<String>(providerModelId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(capabilities.value);
    }
    if (limits.present) {
      map['limits'] = Variable<String>(limits.value);
    }
    if (defaultParams.present) {
      map['default_params'] = Variable<String>(defaultParams.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (lastTestStatus.present) {
      map['last_test_status'] = Variable<String>(lastTestStatus.value);
    }
    if (lastTestMessage.present) {
      map['last_test_message'] = Variable<String>(lastTestMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelCatalogCompanion(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('providerModelId: $providerModelId, ')
          ..write('displayName: $displayName, ')
          ..write('enabled: $enabled, ')
          ..write('capabilities: $capabilities, ')
          ..write('limits: $limits, ')
          ..write('defaultParams: $defaultParams, ')
          ..write('source: $source, ')
          ..write('lastTestStatus: $lastTestStatus, ')
          ..write('lastTestMessage: $lastTestMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MemoryEntriesTable extends MemoryEntries
    with TableInfo<$MemoryEntriesTable, MemoryEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _agentIdMeta =
      const VerificationMeta('agentId');
  @override
  late final GeneratedColumn<int> agentId = GeneratedColumn<int>(
      'agent_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES agents (id)'));
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
      'level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _importanceMeta =
      const VerificationMeta('importance');
  @override
  late final GeneratedColumn<int> importance = GeneratedColumn<int>(
      'importance', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        agentId,
        level,
        title,
        filePath,
        summary,
        type,
        tags,
        importance,
        status,
        source,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_entries';
  @override
  VerificationContext validateIntegrity(Insertable<MemoryEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('agent_id')) {
      context.handle(_agentIdMeta,
          agentId.isAcceptableOrUnknown(data['agent_id']!, _agentIdMeta));
    } else if (isInserting) {
      context.missing(_agentIdMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('importance')) {
      context.handle(
          _importanceMeta,
          importance.isAcceptableOrUnknown(
              data['importance']!, _importanceMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoryEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryEntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      agentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}agent_id'])!,
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}level'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      importance: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}importance'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MemoryEntriesTable createAlias(String alias) {
    return $MemoryEntriesTable(attachedDatabase, alias);
  }
}

class MemoryEntryRow extends DataClass implements Insertable<MemoryEntryRow> {
  final int id;
  final int agentId;
  final String level;
  final String title;
  final String filePath;
  final String summary;
  final String type;
  final String tags;
  final int importance;
  final String status;
  final String source;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MemoryEntryRow(
      {required this.id,
      required this.agentId,
      required this.level,
      required this.title,
      required this.filePath,
      required this.summary,
      required this.type,
      required this.tags,
      required this.importance,
      required this.status,
      required this.source,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['agent_id'] = Variable<int>(agentId);
    map['level'] = Variable<String>(level);
    map['title'] = Variable<String>(title);
    map['file_path'] = Variable<String>(filePath);
    map['summary'] = Variable<String>(summary);
    map['type'] = Variable<String>(type);
    map['tags'] = Variable<String>(tags);
    map['importance'] = Variable<int>(importance);
    map['status'] = Variable<String>(status);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MemoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return MemoryEntriesCompanion(
      id: Value(id),
      agentId: Value(agentId),
      level: Value(level),
      title: Value(title),
      filePath: Value(filePath),
      summary: Value(summary),
      type: Value(type),
      tags: Value(tags),
      importance: Value(importance),
      status: Value(status),
      source: Value(source),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MemoryEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryEntryRow(
      id: serializer.fromJson<int>(json['id']),
      agentId: serializer.fromJson<int>(json['agentId']),
      level: serializer.fromJson<String>(json['level']),
      title: serializer.fromJson<String>(json['title']),
      filePath: serializer.fromJson<String>(json['filePath']),
      summary: serializer.fromJson<String>(json['summary']),
      type: serializer.fromJson<String>(json['type']),
      tags: serializer.fromJson<String>(json['tags']),
      importance: serializer.fromJson<int>(json['importance']),
      status: serializer.fromJson<String>(json['status']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'agentId': serializer.toJson<int>(agentId),
      'level': serializer.toJson<String>(level),
      'title': serializer.toJson<String>(title),
      'filePath': serializer.toJson<String>(filePath),
      'summary': serializer.toJson<String>(summary),
      'type': serializer.toJson<String>(type),
      'tags': serializer.toJson<String>(tags),
      'importance': serializer.toJson<int>(importance),
      'status': serializer.toJson<String>(status),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MemoryEntryRow copyWith(
          {int? id,
          int? agentId,
          String? level,
          String? title,
          String? filePath,
          String? summary,
          String? type,
          String? tags,
          int? importance,
          String? status,
          String? source,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      MemoryEntryRow(
        id: id ?? this.id,
        agentId: agentId ?? this.agentId,
        level: level ?? this.level,
        title: title ?? this.title,
        filePath: filePath ?? this.filePath,
        summary: summary ?? this.summary,
        type: type ?? this.type,
        tags: tags ?? this.tags,
        importance: importance ?? this.importance,
        status: status ?? this.status,
        source: source ?? this.source,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MemoryEntryRow copyWithCompanion(MemoryEntriesCompanion data) {
    return MemoryEntryRow(
      id: data.id.present ? data.id.value : this.id,
      agentId: data.agentId.present ? data.agentId.value : this.agentId,
      level: data.level.present ? data.level.value : this.level,
      title: data.title.present ? data.title.value : this.title,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      summary: data.summary.present ? data.summary.value : this.summary,
      type: data.type.present ? data.type.value : this.type,
      tags: data.tags.present ? data.tags.value : this.tags,
      importance:
          data.importance.present ? data.importance.value : this.importance,
      status: data.status.present ? data.status.value : this.status,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryEntryRow(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('level: $level, ')
          ..write('title: $title, ')
          ..write('filePath: $filePath, ')
          ..write('summary: $summary, ')
          ..write('type: $type, ')
          ..write('tags: $tags, ')
          ..write('importance: $importance, ')
          ..write('status: $status, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, agentId, level, title, filePath, summary,
      type, tags, importance, status, source, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryEntryRow &&
          other.id == this.id &&
          other.agentId == this.agentId &&
          other.level == this.level &&
          other.title == this.title &&
          other.filePath == this.filePath &&
          other.summary == this.summary &&
          other.type == this.type &&
          other.tags == this.tags &&
          other.importance == this.importance &&
          other.status == this.status &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MemoryEntriesCompanion extends UpdateCompanion<MemoryEntryRow> {
  final Value<int> id;
  final Value<int> agentId;
  final Value<String> level;
  final Value<String> title;
  final Value<String> filePath;
  final Value<String> summary;
  final Value<String> type;
  final Value<String> tags;
  final Value<int> importance;
  final Value<String> status;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MemoryEntriesCompanion({
    this.id = const Value.absent(),
    this.agentId = const Value.absent(),
    this.level = const Value.absent(),
    this.title = const Value.absent(),
    this.filePath = const Value.absent(),
    this.summary = const Value.absent(),
    this.type = const Value.absent(),
    this.tags = const Value.absent(),
    this.importance = const Value.absent(),
    this.status = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MemoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int agentId,
    required String level,
    required String title,
    this.filePath = const Value.absent(),
    this.summary = const Value.absent(),
    this.type = const Value.absent(),
    this.tags = const Value.absent(),
    this.importance = const Value.absent(),
    this.status = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : agentId = Value(agentId),
        level = Value(level),
        title = Value(title);
  static Insertable<MemoryEntryRow> custom({
    Expression<int>? id,
    Expression<int>? agentId,
    Expression<String>? level,
    Expression<String>? title,
    Expression<String>? filePath,
    Expression<String>? summary,
    Expression<String>? type,
    Expression<String>? tags,
    Expression<int>? importance,
    Expression<String>? status,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (agentId != null) 'agent_id': agentId,
      if (level != null) 'level': level,
      if (title != null) 'title': title,
      if (filePath != null) 'file_path': filePath,
      if (summary != null) 'summary': summary,
      if (type != null) 'type': type,
      if (tags != null) 'tags': tags,
      if (importance != null) 'importance': importance,
      if (status != null) 'status': status,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MemoryEntriesCompanion copyWith(
      {Value<int>? id,
      Value<int>? agentId,
      Value<String>? level,
      Value<String>? title,
      Value<String>? filePath,
      Value<String>? summary,
      Value<String>? type,
      Value<String>? tags,
      Value<int>? importance,
      Value<String>? status,
      Value<String>? source,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return MemoryEntriesCompanion(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      level: level ?? this.level,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      summary: summary ?? this.summary,
      type: type ?? this.type,
      tags: tags ?? this.tags,
      importance: importance ?? this.importance,
      status: status ?? this.status,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (agentId.present) {
      map['agent_id'] = Variable<int>(agentId.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (importance.present) {
      map['importance'] = Variable<int>(importance.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('level: $level, ')
          ..write('title: $title, ')
          ..write('filePath: $filePath, ')
          ..write('summary: $summary, ')
          ..write('type: $type, ')
          ..write('tags: $tags, ')
          ..write('importance: $importance, ')
          ..write('status: $status, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SkillsTable extends Skills with TableInfo<$SkillsTable, SkillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currentVersionMeta =
      const VerificationMeta('currentVersion');
  @override
  late final GeneratedColumn<int> currentVersion = GeneratedColumn<int>(
      'current_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _parametersSchemaMeta =
      const VerificationMeta('parametersSchema');
  @override
  late final GeneratedColumn<String> parametersSchema = GeneratedColumn<String>(
      'parameters_schema', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _executionStepsMeta =
      const VerificationMeta('executionSteps');
  @override
  late final GeneratedColumn<String> executionSteps = GeneratedColumn<String>(
      'execution_steps', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _permissionScopeMeta =
      const VerificationMeta('permissionScope');
  @override
  late final GeneratedColumn<String> permissionScope = GeneratedColumn<String>(
      'permission_scope', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _riskLevelMeta =
      const VerificationMeta('riskLevel');
  @override
  late final GeneratedColumn<String> riskLevel = GeneratedColumn<String>(
      'risk_level', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('low'));
  static const VerificationMeta _confirmPolicyMeta =
      const VerificationMeta('confirmPolicy');
  @override
  late final GeneratedColumn<String> confirmPolicy = GeneratedColumn<String>(
      'confirm_policy', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('once'));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        description,
        type,
        currentVersion,
        parametersSchema,
        executionSteps,
        permissionScope,
        riskLevel,
        confirmPolicy,
        enabled,
        status,
        createdBy,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skills';
  @override
  VerificationContext validateIntegrity(Insertable<SkillRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('current_version')) {
      context.handle(
          _currentVersionMeta,
          currentVersion.isAcceptableOrUnknown(
              data['current_version']!, _currentVersionMeta));
    }
    if (data.containsKey('parameters_schema')) {
      context.handle(
          _parametersSchemaMeta,
          parametersSchema.isAcceptableOrUnknown(
              data['parameters_schema']!, _parametersSchemaMeta));
    }
    if (data.containsKey('execution_steps')) {
      context.handle(
          _executionStepsMeta,
          executionSteps.isAcceptableOrUnknown(
              data['execution_steps']!, _executionStepsMeta));
    }
    if (data.containsKey('permission_scope')) {
      context.handle(
          _permissionScopeMeta,
          permissionScope.isAcceptableOrUnknown(
              data['permission_scope']!, _permissionScopeMeta));
    }
    if (data.containsKey('risk_level')) {
      context.handle(_riskLevelMeta,
          riskLevel.isAcceptableOrUnknown(data['risk_level']!, _riskLevelMeta));
    }
    if (data.containsKey('confirm_policy')) {
      context.handle(
          _confirmPolicyMeta,
          confirmPolicy.isAcceptableOrUnknown(
              data['confirm_policy']!, _confirmPolicyMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SkillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkillRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      currentVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_version'])!,
      parametersSchema: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}parameters_schema'])!,
      executionSteps: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}execution_steps'])!,
      permissionScope: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}permission_scope'])!,
      riskLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}risk_level'])!,
      confirmPolicy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}confirm_policy'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SkillsTable createAlias(String alias) {
    return $SkillsTable(attachedDatabase, alias);
  }
}

class SkillRow extends DataClass implements Insertable<SkillRow> {
  final int id;
  final String name;
  final String description;
  final String type;
  final int currentVersion;
  final String parametersSchema;
  final String executionSteps;
  final String permissionScope;
  final String riskLevel;
  final String confirmPolicy;
  final bool enabled;
  final String status;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SkillRow(
      {required this.id,
      required this.name,
      required this.description,
      required this.type,
      required this.currentVersion,
      required this.parametersSchema,
      required this.executionSteps,
      required this.permissionScope,
      required this.riskLevel,
      required this.confirmPolicy,
      required this.enabled,
      required this.status,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['type'] = Variable<String>(type);
    map['current_version'] = Variable<int>(currentVersion);
    map['parameters_schema'] = Variable<String>(parametersSchema);
    map['execution_steps'] = Variable<String>(executionSteps);
    map['permission_scope'] = Variable<String>(permissionScope);
    map['risk_level'] = Variable<String>(riskLevel);
    map['confirm_policy'] = Variable<String>(confirmPolicy);
    map['enabled'] = Variable<bool>(enabled);
    map['status'] = Variable<String>(status);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SkillsCompanion toCompanion(bool nullToAbsent) {
    return SkillsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      type: Value(type),
      currentVersion: Value(currentVersion),
      parametersSchema: Value(parametersSchema),
      executionSteps: Value(executionSteps),
      permissionScope: Value(permissionScope),
      riskLevel: Value(riskLevel),
      confirmPolicy: Value(confirmPolicy),
      enabled: Value(enabled),
      status: Value(status),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SkillRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkillRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      type: serializer.fromJson<String>(json['type']),
      currentVersion: serializer.fromJson<int>(json['currentVersion']),
      parametersSchema: serializer.fromJson<String>(json['parametersSchema']),
      executionSteps: serializer.fromJson<String>(json['executionSteps']),
      permissionScope: serializer.fromJson<String>(json['permissionScope']),
      riskLevel: serializer.fromJson<String>(json['riskLevel']),
      confirmPolicy: serializer.fromJson<String>(json['confirmPolicy']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      status: serializer.fromJson<String>(json['status']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'type': serializer.toJson<String>(type),
      'currentVersion': serializer.toJson<int>(currentVersion),
      'parametersSchema': serializer.toJson<String>(parametersSchema),
      'executionSteps': serializer.toJson<String>(executionSteps),
      'permissionScope': serializer.toJson<String>(permissionScope),
      'riskLevel': serializer.toJson<String>(riskLevel),
      'confirmPolicy': serializer.toJson<String>(confirmPolicy),
      'enabled': serializer.toJson<bool>(enabled),
      'status': serializer.toJson<String>(status),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SkillRow copyWith(
          {int? id,
          String? name,
          String? description,
          String? type,
          int? currentVersion,
          String? parametersSchema,
          String? executionSteps,
          String? permissionScope,
          String? riskLevel,
          String? confirmPolicy,
          bool? enabled,
          String? status,
          String? createdBy,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SkillRow(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        type: type ?? this.type,
        currentVersion: currentVersion ?? this.currentVersion,
        parametersSchema: parametersSchema ?? this.parametersSchema,
        executionSteps: executionSteps ?? this.executionSteps,
        permissionScope: permissionScope ?? this.permissionScope,
        riskLevel: riskLevel ?? this.riskLevel,
        confirmPolicy: confirmPolicy ?? this.confirmPolicy,
        enabled: enabled ?? this.enabled,
        status: status ?? this.status,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SkillRow copyWithCompanion(SkillsCompanion data) {
    return SkillRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      type: data.type.present ? data.type.value : this.type,
      currentVersion: data.currentVersion.present
          ? data.currentVersion.value
          : this.currentVersion,
      parametersSchema: data.parametersSchema.present
          ? data.parametersSchema.value
          : this.parametersSchema,
      executionSteps: data.executionSteps.present
          ? data.executionSteps.value
          : this.executionSteps,
      permissionScope: data.permissionScope.present
          ? data.permissionScope.value
          : this.permissionScope,
      riskLevel: data.riskLevel.present ? data.riskLevel.value : this.riskLevel,
      confirmPolicy: data.confirmPolicy.present
          ? data.confirmPolicy.value
          : this.confirmPolicy,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      status: data.status.present ? data.status.value : this.status,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkillRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('parametersSchema: $parametersSchema, ')
          ..write('executionSteps: $executionSteps, ')
          ..write('permissionScope: $permissionScope, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('confirmPolicy: $confirmPolicy, ')
          ..write('enabled: $enabled, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      description,
      type,
      currentVersion,
      parametersSchema,
      executionSteps,
      permissionScope,
      riskLevel,
      confirmPolicy,
      enabled,
      status,
      createdBy,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkillRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.type == this.type &&
          other.currentVersion == this.currentVersion &&
          other.parametersSchema == this.parametersSchema &&
          other.executionSteps == this.executionSteps &&
          other.permissionScope == this.permissionScope &&
          other.riskLevel == this.riskLevel &&
          other.confirmPolicy == this.confirmPolicy &&
          other.enabled == this.enabled &&
          other.status == this.status &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SkillsCompanion extends UpdateCompanion<SkillRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> type;
  final Value<int> currentVersion;
  final Value<String> parametersSchema;
  final Value<String> executionSteps;
  final Value<String> permissionScope;
  final Value<String> riskLevel;
  final Value<String> confirmPolicy;
  final Value<bool> enabled;
  final Value<String> status;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SkillsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.currentVersion = const Value.absent(),
    this.parametersSchema = const Value.absent(),
    this.executionSteps = const Value.absent(),
    this.permissionScope = const Value.absent(),
    this.riskLevel = const Value.absent(),
    this.confirmPolicy = const Value.absent(),
    this.enabled = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SkillsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    required String type,
    this.currentVersion = const Value.absent(),
    this.parametersSchema = const Value.absent(),
    this.executionSteps = const Value.absent(),
    this.permissionScope = const Value.absent(),
    this.riskLevel = const Value.absent(),
    this.confirmPolicy = const Value.absent(),
    this.enabled = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        type = Value(type);
  static Insertable<SkillRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? type,
    Expression<int>? currentVersion,
    Expression<String>? parametersSchema,
    Expression<String>? executionSteps,
    Expression<String>? permissionScope,
    Expression<String>? riskLevel,
    Expression<String>? confirmPolicy,
    Expression<bool>? enabled,
    Expression<String>? status,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (currentVersion != null) 'current_version': currentVersion,
      if (parametersSchema != null) 'parameters_schema': parametersSchema,
      if (executionSteps != null) 'execution_steps': executionSteps,
      if (permissionScope != null) 'permission_scope': permissionScope,
      if (riskLevel != null) 'risk_level': riskLevel,
      if (confirmPolicy != null) 'confirm_policy': confirmPolicy,
      if (enabled != null) 'enabled': enabled,
      if (status != null) 'status': status,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SkillsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? description,
      Value<String>? type,
      Value<int>? currentVersion,
      Value<String>? parametersSchema,
      Value<String>? executionSteps,
      Value<String>? permissionScope,
      Value<String>? riskLevel,
      Value<String>? confirmPolicy,
      Value<bool>? enabled,
      Value<String>? status,
      Value<String>? createdBy,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SkillsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      currentVersion: currentVersion ?? this.currentVersion,
      parametersSchema: parametersSchema ?? this.parametersSchema,
      executionSteps: executionSteps ?? this.executionSteps,
      permissionScope: permissionScope ?? this.permissionScope,
      riskLevel: riskLevel ?? this.riskLevel,
      confirmPolicy: confirmPolicy ?? this.confirmPolicy,
      enabled: enabled ?? this.enabled,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (currentVersion.present) {
      map['current_version'] = Variable<int>(currentVersion.value);
    }
    if (parametersSchema.present) {
      map['parameters_schema'] = Variable<String>(parametersSchema.value);
    }
    if (executionSteps.present) {
      map['execution_steps'] = Variable<String>(executionSteps.value);
    }
    if (permissionScope.present) {
      map['permission_scope'] = Variable<String>(permissionScope.value);
    }
    if (riskLevel.present) {
      map['risk_level'] = Variable<String>(riskLevel.value);
    }
    if (confirmPolicy.present) {
      map['confirm_policy'] = Variable<String>(confirmPolicy.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('parametersSchema: $parametersSchema, ')
          ..write('executionSteps: $executionSteps, ')
          ..write('permissionScope: $permissionScope, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('confirmPolicy: $confirmPolicy, ')
          ..write('enabled: $enabled, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SkillUsageTable extends SkillUsage
    with TableInfo<$SkillUsageTable, SkillUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillUsageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _skillIdMeta =
      const VerificationMeta('skillId');
  @override
  late final GeneratedColumn<int> skillId = GeneratedColumn<int>(
      'skill_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES skills (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _purposeMeta =
      const VerificationMeta('purpose');
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
      'purpose', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _riskLevelMeta =
      const VerificationMeta('riskLevel');
  @override
  late final GeneratedColumn<String> riskLevel = GeneratedColumn<String>(
      'risk_level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _agentScopeMeta =
      const VerificationMeta('agentScope');
  @override
  late final GeneratedColumn<String> agentScope = GeneratedColumn<String>(
      'agent_scope', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        skillId,
        name,
        purpose,
        type,
        riskLevel,
        enabled,
        tags,
        agentScope,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skill_usage';
  @override
  VerificationContext validateIntegrity(Insertable<SkillUsageRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('skill_id')) {
      context.handle(_skillIdMeta,
          skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(_purposeMeta,
          purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta));
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('risk_level')) {
      context.handle(_riskLevelMeta,
          riskLevel.isAcceptableOrUnknown(data['risk_level']!, _riskLevelMeta));
    } else if (isInserting) {
      context.missing(_riskLevelMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('agent_scope')) {
      context.handle(
          _agentScopeMeta,
          agentScope.isAcceptableOrUnknown(
              data['agent_scope']!, _agentScopeMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {skillId};
  @override
  SkillUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkillUsageRow(
      skillId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}skill_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      purpose: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purpose'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      riskLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}risk_level'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      agentScope: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}agent_scope'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SkillUsageTable createAlias(String alias) {
    return $SkillUsageTable(attachedDatabase, alias);
  }
}

class SkillUsageRow extends DataClass implements Insertable<SkillUsageRow> {
  final int skillId;
  final String name;
  final String purpose;
  final String type;
  final String riskLevel;
  final bool enabled;
  final String tags;
  final String agentScope;
  final DateTime updatedAt;
  const SkillUsageRow(
      {required this.skillId,
      required this.name,
      required this.purpose,
      required this.type,
      required this.riskLevel,
      required this.enabled,
      required this.tags,
      required this.agentScope,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['skill_id'] = Variable<int>(skillId);
    map['name'] = Variable<String>(name);
    map['purpose'] = Variable<String>(purpose);
    map['type'] = Variable<String>(type);
    map['risk_level'] = Variable<String>(riskLevel);
    map['enabled'] = Variable<bool>(enabled);
    map['tags'] = Variable<String>(tags);
    map['agent_scope'] = Variable<String>(agentScope);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SkillUsageCompanion toCompanion(bool nullToAbsent) {
    return SkillUsageCompanion(
      skillId: Value(skillId),
      name: Value(name),
      purpose: Value(purpose),
      type: Value(type),
      riskLevel: Value(riskLevel),
      enabled: Value(enabled),
      tags: Value(tags),
      agentScope: Value(agentScope),
      updatedAt: Value(updatedAt),
    );
  }

  factory SkillUsageRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkillUsageRow(
      skillId: serializer.fromJson<int>(json['skillId']),
      name: serializer.fromJson<String>(json['name']),
      purpose: serializer.fromJson<String>(json['purpose']),
      type: serializer.fromJson<String>(json['type']),
      riskLevel: serializer.fromJson<String>(json['riskLevel']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      tags: serializer.fromJson<String>(json['tags']),
      agentScope: serializer.fromJson<String>(json['agentScope']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'skillId': serializer.toJson<int>(skillId),
      'name': serializer.toJson<String>(name),
      'purpose': serializer.toJson<String>(purpose),
      'type': serializer.toJson<String>(type),
      'riskLevel': serializer.toJson<String>(riskLevel),
      'enabled': serializer.toJson<bool>(enabled),
      'tags': serializer.toJson<String>(tags),
      'agentScope': serializer.toJson<String>(agentScope),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SkillUsageRow copyWith(
          {int? skillId,
          String? name,
          String? purpose,
          String? type,
          String? riskLevel,
          bool? enabled,
          String? tags,
          String? agentScope,
          DateTime? updatedAt}) =>
      SkillUsageRow(
        skillId: skillId ?? this.skillId,
        name: name ?? this.name,
        purpose: purpose ?? this.purpose,
        type: type ?? this.type,
        riskLevel: riskLevel ?? this.riskLevel,
        enabled: enabled ?? this.enabled,
        tags: tags ?? this.tags,
        agentScope: agentScope ?? this.agentScope,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SkillUsageRow copyWithCompanion(SkillUsageCompanion data) {
    return SkillUsageRow(
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      name: data.name.present ? data.name.value : this.name,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      type: data.type.present ? data.type.value : this.type,
      riskLevel: data.riskLevel.present ? data.riskLevel.value : this.riskLevel,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      tags: data.tags.present ? data.tags.value : this.tags,
      agentScope:
          data.agentScope.present ? data.agentScope.value : this.agentScope,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkillUsageRow(')
          ..write('skillId: $skillId, ')
          ..write('name: $name, ')
          ..write('purpose: $purpose, ')
          ..write('type: $type, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('enabled: $enabled, ')
          ..write('tags: $tags, ')
          ..write('agentScope: $agentScope, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(skillId, name, purpose, type, riskLevel,
      enabled, tags, agentScope, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkillUsageRow &&
          other.skillId == this.skillId &&
          other.name == this.name &&
          other.purpose == this.purpose &&
          other.type == this.type &&
          other.riskLevel == this.riskLevel &&
          other.enabled == this.enabled &&
          other.tags == this.tags &&
          other.agentScope == this.agentScope &&
          other.updatedAt == this.updatedAt);
}

class SkillUsageCompanion extends UpdateCompanion<SkillUsageRow> {
  final Value<int> skillId;
  final Value<String> name;
  final Value<String> purpose;
  final Value<String> type;
  final Value<String> riskLevel;
  final Value<bool> enabled;
  final Value<String> tags;
  final Value<String> agentScope;
  final Value<DateTime> updatedAt;
  const SkillUsageCompanion({
    this.skillId = const Value.absent(),
    this.name = const Value.absent(),
    this.purpose = const Value.absent(),
    this.type = const Value.absent(),
    this.riskLevel = const Value.absent(),
    this.enabled = const Value.absent(),
    this.tags = const Value.absent(),
    this.agentScope = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SkillUsageCompanion.insert({
    this.skillId = const Value.absent(),
    required String name,
    required String purpose,
    required String type,
    required String riskLevel,
    this.enabled = const Value.absent(),
    this.tags = const Value.absent(),
    this.agentScope = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        purpose = Value(purpose),
        type = Value(type),
        riskLevel = Value(riskLevel);
  static Insertable<SkillUsageRow> custom({
    Expression<int>? skillId,
    Expression<String>? name,
    Expression<String>? purpose,
    Expression<String>? type,
    Expression<String>? riskLevel,
    Expression<bool>? enabled,
    Expression<String>? tags,
    Expression<String>? agentScope,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (skillId != null) 'skill_id': skillId,
      if (name != null) 'name': name,
      if (purpose != null) 'purpose': purpose,
      if (type != null) 'type': type,
      if (riskLevel != null) 'risk_level': riskLevel,
      if (enabled != null) 'enabled': enabled,
      if (tags != null) 'tags': tags,
      if (agentScope != null) 'agent_scope': agentScope,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SkillUsageCompanion copyWith(
      {Value<int>? skillId,
      Value<String>? name,
      Value<String>? purpose,
      Value<String>? type,
      Value<String>? riskLevel,
      Value<bool>? enabled,
      Value<String>? tags,
      Value<String>? agentScope,
      Value<DateTime>? updatedAt}) {
    return SkillUsageCompanion(
      skillId: skillId ?? this.skillId,
      name: name ?? this.name,
      purpose: purpose ?? this.purpose,
      type: type ?? this.type,
      riskLevel: riskLevel ?? this.riskLevel,
      enabled: enabled ?? this.enabled,
      tags: tags ?? this.tags,
      agentScope: agentScope ?? this.agentScope,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (skillId.present) {
      map['skill_id'] = Variable<int>(skillId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (riskLevel.present) {
      map['risk_level'] = Variable<String>(riskLevel.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (agentScope.present) {
      map['agent_scope'] = Variable<String>(agentScope.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillUsageCompanion(')
          ..write('skillId: $skillId, ')
          ..write('name: $name, ')
          ..write('purpose: $purpose, ')
          ..write('type: $type, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('enabled: $enabled, ')
          ..write('tags: $tags, ')
          ..write('agentScope: $agentScope, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SkillVersionsTable extends SkillVersions
    with TableInfo<$SkillVersionsTable, SkillVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _skillIdMeta =
      const VerificationMeta('skillId');
  @override
  late final GeneratedColumn<int> skillId = GeneratedColumn<int>(
      'skill_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES skills (id)'));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _purposeMeta =
      const VerificationMeta('purpose');
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
      'purpose', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _parametersSchemaMeta =
      const VerificationMeta('parametersSchema');
  @override
  late final GeneratedColumn<String> parametersSchema = GeneratedColumn<String>(
      'parameters_schema', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _executionStepsMeta =
      const VerificationMeta('executionSteps');
  @override
  late final GeneratedColumn<String> executionSteps = GeneratedColumn<String>(
      'execution_steps', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _permissionScopeMeta =
      const VerificationMeta('permissionScope');
  @override
  late final GeneratedColumn<String> permissionScope = GeneratedColumn<String>(
      'permission_scope', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _riskLevelMeta =
      const VerificationMeta('riskLevel');
  @override
  late final GeneratedColumn<String> riskLevel = GeneratedColumn<String>(
      'risk_level', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _confirmPolicyMeta =
      const VerificationMeta('confirmPolicy');
  @override
  late final GeneratedColumn<String> confirmPolicy = GeneratedColumn<String>(
      'confirm_policy', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _changeReasonMeta =
      const VerificationMeta('changeReason');
  @override
  late final GeneratedColumn<String> changeReason = GeneratedColumn<String>(
      'change_reason', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        skillId,
        version,
        purpose,
        parametersSchema,
        executionSteps,
        permissionScope,
        riskLevel,
        confirmPolicy,
        changeReason,
        createdBy,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skill_versions';
  @override
  VerificationContext validateIntegrity(Insertable<SkillVersionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('skill_id')) {
      context.handle(_skillIdMeta,
          skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta));
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(_purposeMeta,
          purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta));
    }
    if (data.containsKey('parameters_schema')) {
      context.handle(
          _parametersSchemaMeta,
          parametersSchema.isAcceptableOrUnknown(
              data['parameters_schema']!, _parametersSchemaMeta));
    }
    if (data.containsKey('execution_steps')) {
      context.handle(
          _executionStepsMeta,
          executionSteps.isAcceptableOrUnknown(
              data['execution_steps']!, _executionStepsMeta));
    }
    if (data.containsKey('permission_scope')) {
      context.handle(
          _permissionScopeMeta,
          permissionScope.isAcceptableOrUnknown(
              data['permission_scope']!, _permissionScopeMeta));
    }
    if (data.containsKey('risk_level')) {
      context.handle(_riskLevelMeta,
          riskLevel.isAcceptableOrUnknown(data['risk_level']!, _riskLevelMeta));
    }
    if (data.containsKey('confirm_policy')) {
      context.handle(
          _confirmPolicyMeta,
          confirmPolicy.isAcceptableOrUnknown(
              data['confirm_policy']!, _confirmPolicyMeta));
    }
    if (data.containsKey('change_reason')) {
      context.handle(
          _changeReasonMeta,
          changeReason.isAcceptableOrUnknown(
              data['change_reason']!, _changeReasonMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SkillVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkillVersionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      skillId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}skill_id'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      purpose: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purpose'])!,
      parametersSchema: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}parameters_schema'])!,
      executionSteps: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}execution_steps'])!,
      permissionScope: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}permission_scope'])!,
      riskLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}risk_level'])!,
      confirmPolicy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}confirm_policy'])!,
      changeReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}change_reason'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SkillVersionsTable createAlias(String alias) {
    return $SkillVersionsTable(attachedDatabase, alias);
  }
}

class SkillVersionRow extends DataClass implements Insertable<SkillVersionRow> {
  final int id;
  final int skillId;
  final int version;
  final String purpose;
  final String parametersSchema;
  final String executionSteps;
  final String permissionScope;
  final String riskLevel;
  final String confirmPolicy;
  final String changeReason;
  final String createdBy;
  final DateTime createdAt;
  const SkillVersionRow(
      {required this.id,
      required this.skillId,
      required this.version,
      required this.purpose,
      required this.parametersSchema,
      required this.executionSteps,
      required this.permissionScope,
      required this.riskLevel,
      required this.confirmPolicy,
      required this.changeReason,
      required this.createdBy,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['skill_id'] = Variable<int>(skillId);
    map['version'] = Variable<int>(version);
    map['purpose'] = Variable<String>(purpose);
    map['parameters_schema'] = Variable<String>(parametersSchema);
    map['execution_steps'] = Variable<String>(executionSteps);
    map['permission_scope'] = Variable<String>(permissionScope);
    map['risk_level'] = Variable<String>(riskLevel);
    map['confirm_policy'] = Variable<String>(confirmPolicy);
    map['change_reason'] = Variable<String>(changeReason);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SkillVersionsCompanion toCompanion(bool nullToAbsent) {
    return SkillVersionsCompanion(
      id: Value(id),
      skillId: Value(skillId),
      version: Value(version),
      purpose: Value(purpose),
      parametersSchema: Value(parametersSchema),
      executionSteps: Value(executionSteps),
      permissionScope: Value(permissionScope),
      riskLevel: Value(riskLevel),
      confirmPolicy: Value(confirmPolicy),
      changeReason: Value(changeReason),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
    );
  }

  factory SkillVersionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkillVersionRow(
      id: serializer.fromJson<int>(json['id']),
      skillId: serializer.fromJson<int>(json['skillId']),
      version: serializer.fromJson<int>(json['version']),
      purpose: serializer.fromJson<String>(json['purpose']),
      parametersSchema: serializer.fromJson<String>(json['parametersSchema']),
      executionSteps: serializer.fromJson<String>(json['executionSteps']),
      permissionScope: serializer.fromJson<String>(json['permissionScope']),
      riskLevel: serializer.fromJson<String>(json['riskLevel']),
      confirmPolicy: serializer.fromJson<String>(json['confirmPolicy']),
      changeReason: serializer.fromJson<String>(json['changeReason']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'skillId': serializer.toJson<int>(skillId),
      'version': serializer.toJson<int>(version),
      'purpose': serializer.toJson<String>(purpose),
      'parametersSchema': serializer.toJson<String>(parametersSchema),
      'executionSteps': serializer.toJson<String>(executionSteps),
      'permissionScope': serializer.toJson<String>(permissionScope),
      'riskLevel': serializer.toJson<String>(riskLevel),
      'confirmPolicy': serializer.toJson<String>(confirmPolicy),
      'changeReason': serializer.toJson<String>(changeReason),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SkillVersionRow copyWith(
          {int? id,
          int? skillId,
          int? version,
          String? purpose,
          String? parametersSchema,
          String? executionSteps,
          String? permissionScope,
          String? riskLevel,
          String? confirmPolicy,
          String? changeReason,
          String? createdBy,
          DateTime? createdAt}) =>
      SkillVersionRow(
        id: id ?? this.id,
        skillId: skillId ?? this.skillId,
        version: version ?? this.version,
        purpose: purpose ?? this.purpose,
        parametersSchema: parametersSchema ?? this.parametersSchema,
        executionSteps: executionSteps ?? this.executionSteps,
        permissionScope: permissionScope ?? this.permissionScope,
        riskLevel: riskLevel ?? this.riskLevel,
        confirmPolicy: confirmPolicy ?? this.confirmPolicy,
        changeReason: changeReason ?? this.changeReason,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
      );
  SkillVersionRow copyWithCompanion(SkillVersionsCompanion data) {
    return SkillVersionRow(
      id: data.id.present ? data.id.value : this.id,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      version: data.version.present ? data.version.value : this.version,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      parametersSchema: data.parametersSchema.present
          ? data.parametersSchema.value
          : this.parametersSchema,
      executionSteps: data.executionSteps.present
          ? data.executionSteps.value
          : this.executionSteps,
      permissionScope: data.permissionScope.present
          ? data.permissionScope.value
          : this.permissionScope,
      riskLevel: data.riskLevel.present ? data.riskLevel.value : this.riskLevel,
      confirmPolicy: data.confirmPolicy.present
          ? data.confirmPolicy.value
          : this.confirmPolicy,
      changeReason: data.changeReason.present
          ? data.changeReason.value
          : this.changeReason,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkillVersionRow(')
          ..write('id: $id, ')
          ..write('skillId: $skillId, ')
          ..write('version: $version, ')
          ..write('purpose: $purpose, ')
          ..write('parametersSchema: $parametersSchema, ')
          ..write('executionSteps: $executionSteps, ')
          ..write('permissionScope: $permissionScope, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('confirmPolicy: $confirmPolicy, ')
          ..write('changeReason: $changeReason, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      skillId,
      version,
      purpose,
      parametersSchema,
      executionSteps,
      permissionScope,
      riskLevel,
      confirmPolicy,
      changeReason,
      createdBy,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkillVersionRow &&
          other.id == this.id &&
          other.skillId == this.skillId &&
          other.version == this.version &&
          other.purpose == this.purpose &&
          other.parametersSchema == this.parametersSchema &&
          other.executionSteps == this.executionSteps &&
          other.permissionScope == this.permissionScope &&
          other.riskLevel == this.riskLevel &&
          other.confirmPolicy == this.confirmPolicy &&
          other.changeReason == this.changeReason &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt);
}

class SkillVersionsCompanion extends UpdateCompanion<SkillVersionRow> {
  final Value<int> id;
  final Value<int> skillId;
  final Value<int> version;
  final Value<String> purpose;
  final Value<String> parametersSchema;
  final Value<String> executionSteps;
  final Value<String> permissionScope;
  final Value<String> riskLevel;
  final Value<String> confirmPolicy;
  final Value<String> changeReason;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  const SkillVersionsCompanion({
    this.id = const Value.absent(),
    this.skillId = const Value.absent(),
    this.version = const Value.absent(),
    this.purpose = const Value.absent(),
    this.parametersSchema = const Value.absent(),
    this.executionSteps = const Value.absent(),
    this.permissionScope = const Value.absent(),
    this.riskLevel = const Value.absent(),
    this.confirmPolicy = const Value.absent(),
    this.changeReason = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SkillVersionsCompanion.insert({
    this.id = const Value.absent(),
    required int skillId,
    required int version,
    this.purpose = const Value.absent(),
    this.parametersSchema = const Value.absent(),
    this.executionSteps = const Value.absent(),
    this.permissionScope = const Value.absent(),
    this.riskLevel = const Value.absent(),
    this.confirmPolicy = const Value.absent(),
    this.changeReason = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : skillId = Value(skillId),
        version = Value(version);
  static Insertable<SkillVersionRow> custom({
    Expression<int>? id,
    Expression<int>? skillId,
    Expression<int>? version,
    Expression<String>? purpose,
    Expression<String>? parametersSchema,
    Expression<String>? executionSteps,
    Expression<String>? permissionScope,
    Expression<String>? riskLevel,
    Expression<String>? confirmPolicy,
    Expression<String>? changeReason,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (skillId != null) 'skill_id': skillId,
      if (version != null) 'version': version,
      if (purpose != null) 'purpose': purpose,
      if (parametersSchema != null) 'parameters_schema': parametersSchema,
      if (executionSteps != null) 'execution_steps': executionSteps,
      if (permissionScope != null) 'permission_scope': permissionScope,
      if (riskLevel != null) 'risk_level': riskLevel,
      if (confirmPolicy != null) 'confirm_policy': confirmPolicy,
      if (changeReason != null) 'change_reason': changeReason,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SkillVersionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? skillId,
      Value<int>? version,
      Value<String>? purpose,
      Value<String>? parametersSchema,
      Value<String>? executionSteps,
      Value<String>? permissionScope,
      Value<String>? riskLevel,
      Value<String>? confirmPolicy,
      Value<String>? changeReason,
      Value<String>? createdBy,
      Value<DateTime>? createdAt}) {
    return SkillVersionsCompanion(
      id: id ?? this.id,
      skillId: skillId ?? this.skillId,
      version: version ?? this.version,
      purpose: purpose ?? this.purpose,
      parametersSchema: parametersSchema ?? this.parametersSchema,
      executionSteps: executionSteps ?? this.executionSteps,
      permissionScope: permissionScope ?? this.permissionScope,
      riskLevel: riskLevel ?? this.riskLevel,
      confirmPolicy: confirmPolicy ?? this.confirmPolicy,
      changeReason: changeReason ?? this.changeReason,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<int>(skillId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (parametersSchema.present) {
      map['parameters_schema'] = Variable<String>(parametersSchema.value);
    }
    if (executionSteps.present) {
      map['execution_steps'] = Variable<String>(executionSteps.value);
    }
    if (permissionScope.present) {
      map['permission_scope'] = Variable<String>(permissionScope.value);
    }
    if (riskLevel.present) {
      map['risk_level'] = Variable<String>(riskLevel.value);
    }
    if (confirmPolicy.present) {
      map['confirm_policy'] = Variable<String>(confirmPolicy.value);
    }
    if (changeReason.present) {
      map['change_reason'] = Variable<String>(changeReason.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillVersionsCompanion(')
          ..write('id: $id, ')
          ..write('skillId: $skillId, ')
          ..write('version: $version, ')
          ..write('purpose: $purpose, ')
          ..write('parametersSchema: $parametersSchema, ')
          ..write('executionSteps: $executionSteps, ')
          ..write('permissionScope: $permissionScope, ')
          ..write('riskLevel: $riskLevel, ')
          ..write('confirmPolicy: $confirmPolicy, ')
          ..write('changeReason: $changeReason, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WorkflowsTable extends Workflows
    with TableInfo<$WorkflowsTable, WorkflowRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkflowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _triggerRuleMeta =
      const VerificationMeta('triggerRule');
  @override
  late final GeneratedColumn<String> triggerRule = GeneratedColumn<String>(
      'trigger_rule', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<String> steps = GeneratedColumn<String>(
      'steps', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _requiredConfirmationsMeta =
      const VerificationMeta('requiredConfirmations');
  @override
  late final GeneratedColumn<String> requiredConfirmations =
      GeneratedColumn<String>('required_confirmations', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        description,
        triggerRule,
        steps,
        requiredConfirmations,
        enabled,
        createdBy,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workflows';
  @override
  VerificationContext validateIntegrity(Insertable<WorkflowRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('trigger_rule')) {
      context.handle(
          _triggerRuleMeta,
          triggerRule.isAcceptableOrUnknown(
              data['trigger_rule']!, _triggerRuleMeta));
    }
    if (data.containsKey('steps')) {
      context.handle(
          _stepsMeta, steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta));
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('required_confirmations')) {
      context.handle(
          _requiredConfirmationsMeta,
          requiredConfirmations.isAcceptableOrUnknown(
              data['required_confirmations']!, _requiredConfirmationsMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkflowRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkflowRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      triggerRule: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}trigger_rule'])!,
      steps: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}steps'])!,
      requiredConfirmations: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}required_confirmations'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $WorkflowsTable createAlias(String alias) {
    return $WorkflowsTable(attachedDatabase, alias);
  }
}

class WorkflowRow extends DataClass implements Insertable<WorkflowRow> {
  final int id;
  final String name;
  final String description;
  final String triggerRule;
  final String steps;
  final String requiredConfirmations;
  final bool enabled;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WorkflowRow(
      {required this.id,
      required this.name,
      required this.description,
      required this.triggerRule,
      required this.steps,
      required this.requiredConfirmations,
      required this.enabled,
      required this.createdBy,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['trigger_rule'] = Variable<String>(triggerRule);
    map['steps'] = Variable<String>(steps);
    map['required_confirmations'] = Variable<String>(requiredConfirmations);
    map['enabled'] = Variable<bool>(enabled);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkflowsCompanion toCompanion(bool nullToAbsent) {
    return WorkflowsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      triggerRule: Value(triggerRule),
      steps: Value(steps),
      requiredConfirmations: Value(requiredConfirmations),
      enabled: Value(enabled),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkflowRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkflowRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      triggerRule: serializer.fromJson<String>(json['triggerRule']),
      steps: serializer.fromJson<String>(json['steps']),
      requiredConfirmations:
          serializer.fromJson<String>(json['requiredConfirmations']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'triggerRule': serializer.toJson<String>(triggerRule),
      'steps': serializer.toJson<String>(steps),
      'requiredConfirmations': serializer.toJson<String>(requiredConfirmations),
      'enabled': serializer.toJson<bool>(enabled),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorkflowRow copyWith(
          {int? id,
          String? name,
          String? description,
          String? triggerRule,
          String? steps,
          String? requiredConfirmations,
          bool? enabled,
          String? createdBy,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      WorkflowRow(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        triggerRule: triggerRule ?? this.triggerRule,
        steps: steps ?? this.steps,
        requiredConfirmations:
            requiredConfirmations ?? this.requiredConfirmations,
        enabled: enabled ?? this.enabled,
        createdBy: createdBy ?? this.createdBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  WorkflowRow copyWithCompanion(WorkflowsCompanion data) {
    return WorkflowRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      triggerRule:
          data.triggerRule.present ? data.triggerRule.value : this.triggerRule,
      steps: data.steps.present ? data.steps.value : this.steps,
      requiredConfirmations: data.requiredConfirmations.present
          ? data.requiredConfirmations.value
          : this.requiredConfirmations,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkflowRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('triggerRule: $triggerRule, ')
          ..write('steps: $steps, ')
          ..write('requiredConfirmations: $requiredConfirmations, ')
          ..write('enabled: $enabled, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, triggerRule, steps,
      requiredConfirmations, enabled, createdBy, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkflowRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.triggerRule == this.triggerRule &&
          other.steps == this.steps &&
          other.requiredConfirmations == this.requiredConfirmations &&
          other.enabled == this.enabled &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorkflowsCompanion extends UpdateCompanion<WorkflowRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> triggerRule;
  final Value<String> steps;
  final Value<String> requiredConfirmations;
  final Value<bool> enabled;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const WorkflowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.triggerRule = const Value.absent(),
    this.steps = const Value.absent(),
    this.requiredConfirmations = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WorkflowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.triggerRule = const Value.absent(),
    required String steps,
    this.requiredConfirmations = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        steps = Value(steps);
  static Insertable<WorkflowRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? triggerRule,
    Expression<String>? steps,
    Expression<String>? requiredConfirmations,
    Expression<bool>? enabled,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (triggerRule != null) 'trigger_rule': triggerRule,
      if (steps != null) 'steps': steps,
      if (requiredConfirmations != null)
        'required_confirmations': requiredConfirmations,
      if (enabled != null) 'enabled': enabled,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WorkflowsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? description,
      Value<String>? triggerRule,
      Value<String>? steps,
      Value<String>? requiredConfirmations,
      Value<bool>? enabled,
      Value<String>? createdBy,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return WorkflowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      triggerRule: triggerRule ?? this.triggerRule,
      steps: steps ?? this.steps,
      requiredConfirmations:
          requiredConfirmations ?? this.requiredConfirmations,
      enabled: enabled ?? this.enabled,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (triggerRule.present) {
      map['trigger_rule'] = Variable<String>(triggerRule.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(steps.value);
    }
    if (requiredConfirmations.present) {
      map['required_confirmations'] =
          Variable<String>(requiredConfirmations.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkflowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('triggerRule: $triggerRule, ')
          ..write('steps: $steps, ')
          ..write('requiredConfirmations: $requiredConfirmations, ')
          ..write('enabled: $enabled, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ModelCallLogsTable extends ModelCallLogs
    with TableInfo<$ModelCallLogsTable, ModelCallLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelCallLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _agentIdMeta =
      const VerificationMeta('agentId');
  @override
  late final GeneratedColumn<int> agentId = GeneratedColumn<int>(
      'agent_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _channelIdMeta =
      const VerificationMeta('channelId');
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
      'channel_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _modelIdMeta =
      const VerificationMeta('modelId');
  @override
  late final GeneratedColumn<int> modelId = GeneratedColumn<int>(
      'model_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _requestMeta =
      const VerificationMeta('request');
  @override
  late final GeneratedColumn<String> request = GeneratedColumn<String>(
      'request', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _responseMeta =
      const VerificationMeta('response');
  @override
  late final GeneratedColumn<String> response = GeneratedColumn<String>(
      'response', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
      'error', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        agentId,
        channelId,
        modelId,
        request,
        response,
        status,
        error,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_call_logs';
  @override
  VerificationContext validateIntegrity(Insertable<ModelCallLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('agent_id')) {
      context.handle(_agentIdMeta,
          agentId.isAcceptableOrUnknown(data['agent_id']!, _agentIdMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(_channelIdMeta,
          channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta));
    }
    if (data.containsKey('model_id')) {
      context.handle(_modelIdMeta,
          modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta));
    }
    if (data.containsKey('request')) {
      context.handle(_requestMeta,
          request.isAcceptableOrUnknown(data['request']!, _requestMeta));
    }
    if (data.containsKey('response')) {
      context.handle(_responseMeta,
          response.isAcceptableOrUnknown(data['response']!, _responseMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('error')) {
      context.handle(
          _errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelCallLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelCallLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      agentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}agent_id'])!,
      channelId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}channel_id'])!,
      modelId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}model_id'])!,
      request: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request'])!,
      response: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}response'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      error: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ModelCallLogsTable createAlias(String alias) {
    return $ModelCallLogsTable(attachedDatabase, alias);
  }
}

class ModelCallLogRow extends DataClass implements Insertable<ModelCallLogRow> {
  final int id;
  final int agentId;
  final int channelId;
  final int modelId;
  final String request;
  final String response;
  final String status;
  final String error;
  final DateTime createdAt;
  const ModelCallLogRow(
      {required this.id,
      required this.agentId,
      required this.channelId,
      required this.modelId,
      required this.request,
      required this.response,
      required this.status,
      required this.error,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['agent_id'] = Variable<int>(agentId);
    map['channel_id'] = Variable<int>(channelId);
    map['model_id'] = Variable<int>(modelId);
    map['request'] = Variable<String>(request);
    map['response'] = Variable<String>(response);
    map['status'] = Variable<String>(status);
    map['error'] = Variable<String>(error);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ModelCallLogsCompanion toCompanion(bool nullToAbsent) {
    return ModelCallLogsCompanion(
      id: Value(id),
      agentId: Value(agentId),
      channelId: Value(channelId),
      modelId: Value(modelId),
      request: Value(request),
      response: Value(response),
      status: Value(status),
      error: Value(error),
      createdAt: Value(createdAt),
    );
  }

  factory ModelCallLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelCallLogRow(
      id: serializer.fromJson<int>(json['id']),
      agentId: serializer.fromJson<int>(json['agentId']),
      channelId: serializer.fromJson<int>(json['channelId']),
      modelId: serializer.fromJson<int>(json['modelId']),
      request: serializer.fromJson<String>(json['request']),
      response: serializer.fromJson<String>(json['response']),
      status: serializer.fromJson<String>(json['status']),
      error: serializer.fromJson<String>(json['error']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'agentId': serializer.toJson<int>(agentId),
      'channelId': serializer.toJson<int>(channelId),
      'modelId': serializer.toJson<int>(modelId),
      'request': serializer.toJson<String>(request),
      'response': serializer.toJson<String>(response),
      'status': serializer.toJson<String>(status),
      'error': serializer.toJson<String>(error),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ModelCallLogRow copyWith(
          {int? id,
          int? agentId,
          int? channelId,
          int? modelId,
          String? request,
          String? response,
          String? status,
          String? error,
          DateTime? createdAt}) =>
      ModelCallLogRow(
        id: id ?? this.id,
        agentId: agentId ?? this.agentId,
        channelId: channelId ?? this.channelId,
        modelId: modelId ?? this.modelId,
        request: request ?? this.request,
        response: response ?? this.response,
        status: status ?? this.status,
        error: error ?? this.error,
        createdAt: createdAt ?? this.createdAt,
      );
  ModelCallLogRow copyWithCompanion(ModelCallLogsCompanion data) {
    return ModelCallLogRow(
      id: data.id.present ? data.id.value : this.id,
      agentId: data.agentId.present ? data.agentId.value : this.agentId,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      request: data.request.present ? data.request.value : this.request,
      response: data.response.present ? data.response.value : this.response,
      status: data.status.present ? data.status.value : this.status,
      error: data.error.present ? data.error.value : this.error,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelCallLogRow(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('channelId: $channelId, ')
          ..write('modelId: $modelId, ')
          ..write('request: $request, ')
          ..write('response: $response, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, agentId, channelId, modelId, request,
      response, status, error, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelCallLogRow &&
          other.id == this.id &&
          other.agentId == this.agentId &&
          other.channelId == this.channelId &&
          other.modelId == this.modelId &&
          other.request == this.request &&
          other.response == this.response &&
          other.status == this.status &&
          other.error == this.error &&
          other.createdAt == this.createdAt);
}

class ModelCallLogsCompanion extends UpdateCompanion<ModelCallLogRow> {
  final Value<int> id;
  final Value<int> agentId;
  final Value<int> channelId;
  final Value<int> modelId;
  final Value<String> request;
  final Value<String> response;
  final Value<String> status;
  final Value<String> error;
  final Value<DateTime> createdAt;
  const ModelCallLogsCompanion({
    this.id = const Value.absent(),
    this.agentId = const Value.absent(),
    this.channelId = const Value.absent(),
    this.modelId = const Value.absent(),
    this.request = const Value.absent(),
    this.response = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ModelCallLogsCompanion.insert({
    this.id = const Value.absent(),
    this.agentId = const Value.absent(),
    this.channelId = const Value.absent(),
    this.modelId = const Value.absent(),
    this.request = const Value.absent(),
    this.response = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  static Insertable<ModelCallLogRow> custom({
    Expression<int>? id,
    Expression<int>? agentId,
    Expression<int>? channelId,
    Expression<int>? modelId,
    Expression<String>? request,
    Expression<String>? response,
    Expression<String>? status,
    Expression<String>? error,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (agentId != null) 'agent_id': agentId,
      if (channelId != null) 'channel_id': channelId,
      if (modelId != null) 'model_id': modelId,
      if (request != null) 'request': request,
      if (response != null) 'response': response,
      if (status != null) 'status': status,
      if (error != null) 'error': error,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ModelCallLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? agentId,
      Value<int>? channelId,
      Value<int>? modelId,
      Value<String>? request,
      Value<String>? response,
      Value<String>? status,
      Value<String>? error,
      Value<DateTime>? createdAt}) {
    return ModelCallLogsCompanion(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      channelId: channelId ?? this.channelId,
      modelId: modelId ?? this.modelId,
      request: request ?? this.request,
      response: response ?? this.response,
      status: status ?? this.status,
      error: error ?? this.error,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (agentId.present) {
      map['agent_id'] = Variable<int>(agentId.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<int>(modelId.value);
    }
    if (request.present) {
      map['request'] = Variable<String>(request.value);
    }
    if (response.present) {
      map['response'] = Variable<String>(response.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelCallLogsCompanion(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('channelId: $channelId, ')
          ..write('modelId: $modelId, ')
          ..write('request: $request, ')
          ..write('response: $response, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExecutionLogsTable extends ExecutionLogs
    with TableInfo<$ExecutionLogsTable, ExecutionLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExecutionLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _skillIdMeta =
      const VerificationMeta('skillId');
  @override
  late final GeneratedColumn<int> skillId = GeneratedColumn<int>(
      'skill_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _agentIdMeta =
      const VerificationMeta('agentId');
  @override
  late final GeneratedColumn<int> agentId = GeneratedColumn<int>(
      'agent_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _workflowIdMeta =
      const VerificationMeta('workflowId');
  @override
  late final GeneratedColumn<int> workflowId = GeneratedColumn<int>(
      'workflow_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _capabilityMeta =
      const VerificationMeta('capability');
  @override
  late final GeneratedColumn<String> capability = GeneratedColumn<String>(
      'capability', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paramsMeta = const VerificationMeta('params');
  @override
  late final GeneratedColumn<String> params = GeneratedColumn<String>(
      'params', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _outputMeta = const VerificationMeta('output');
  @override
  late final GeneratedColumn<String> output = GeneratedColumn<String>(
      'output', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
      'error', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        skillId,
        agentId,
        workflowId,
        capability,
        params,
        status,
        output,
        error,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'execution_logs';
  @override
  VerificationContext validateIntegrity(Insertable<ExecutionLogRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('skill_id')) {
      context.handle(_skillIdMeta,
          skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta));
    }
    if (data.containsKey('agent_id')) {
      context.handle(_agentIdMeta,
          agentId.isAcceptableOrUnknown(data['agent_id']!, _agentIdMeta));
    }
    if (data.containsKey('workflow_id')) {
      context.handle(
          _workflowIdMeta,
          workflowId.isAcceptableOrUnknown(
              data['workflow_id']!, _workflowIdMeta));
    }
    if (data.containsKey('capability')) {
      context.handle(
          _capabilityMeta,
          capability.isAcceptableOrUnknown(
              data['capability']!, _capabilityMeta));
    }
    if (data.containsKey('params')) {
      context.handle(_paramsMeta,
          params.isAcceptableOrUnknown(data['params']!, _paramsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('output')) {
      context.handle(_outputMeta,
          output.isAcceptableOrUnknown(data['output']!, _outputMeta));
    }
    if (data.containsKey('error')) {
      context.handle(
          _errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExecutionLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExecutionLogRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      skillId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}skill_id'])!,
      agentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}agent_id'])!,
      workflowId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}workflow_id'])!,
      capability: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capability'])!,
      params: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}params'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      output: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}output'])!,
      error: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ExecutionLogsTable createAlias(String alias) {
    return $ExecutionLogsTable(attachedDatabase, alias);
  }
}

class ExecutionLogRow extends DataClass implements Insertable<ExecutionLogRow> {
  final int id;
  final int skillId;
  final int agentId;
  final int workflowId;
  final String capability;
  final String params;
  final String status;
  final String output;
  final String error;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ExecutionLogRow(
      {required this.id,
      required this.skillId,
      required this.agentId,
      required this.workflowId,
      required this.capability,
      required this.params,
      required this.status,
      required this.output,
      required this.error,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['skill_id'] = Variable<int>(skillId);
    map['agent_id'] = Variable<int>(agentId);
    map['workflow_id'] = Variable<int>(workflowId);
    map['capability'] = Variable<String>(capability);
    map['params'] = Variable<String>(params);
    map['status'] = Variable<String>(status);
    map['output'] = Variable<String>(output);
    map['error'] = Variable<String>(error);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExecutionLogsCompanion toCompanion(bool nullToAbsent) {
    return ExecutionLogsCompanion(
      id: Value(id),
      skillId: Value(skillId),
      agentId: Value(agentId),
      workflowId: Value(workflowId),
      capability: Value(capability),
      params: Value(params),
      status: Value(status),
      output: Value(output),
      error: Value(error),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExecutionLogRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExecutionLogRow(
      id: serializer.fromJson<int>(json['id']),
      skillId: serializer.fromJson<int>(json['skillId']),
      agentId: serializer.fromJson<int>(json['agentId']),
      workflowId: serializer.fromJson<int>(json['workflowId']),
      capability: serializer.fromJson<String>(json['capability']),
      params: serializer.fromJson<String>(json['params']),
      status: serializer.fromJson<String>(json['status']),
      output: serializer.fromJson<String>(json['output']),
      error: serializer.fromJson<String>(json['error']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'skillId': serializer.toJson<int>(skillId),
      'agentId': serializer.toJson<int>(agentId),
      'workflowId': serializer.toJson<int>(workflowId),
      'capability': serializer.toJson<String>(capability),
      'params': serializer.toJson<String>(params),
      'status': serializer.toJson<String>(status),
      'output': serializer.toJson<String>(output),
      'error': serializer.toJson<String>(error),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExecutionLogRow copyWith(
          {int? id,
          int? skillId,
          int? agentId,
          int? workflowId,
          String? capability,
          String? params,
          String? status,
          String? output,
          String? error,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ExecutionLogRow(
        id: id ?? this.id,
        skillId: skillId ?? this.skillId,
        agentId: agentId ?? this.agentId,
        workflowId: workflowId ?? this.workflowId,
        capability: capability ?? this.capability,
        params: params ?? this.params,
        status: status ?? this.status,
        output: output ?? this.output,
        error: error ?? this.error,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ExecutionLogRow copyWithCompanion(ExecutionLogsCompanion data) {
    return ExecutionLogRow(
      id: data.id.present ? data.id.value : this.id,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      agentId: data.agentId.present ? data.agentId.value : this.agentId,
      workflowId:
          data.workflowId.present ? data.workflowId.value : this.workflowId,
      capability:
          data.capability.present ? data.capability.value : this.capability,
      params: data.params.present ? data.params.value : this.params,
      status: data.status.present ? data.status.value : this.status,
      output: data.output.present ? data.output.value : this.output,
      error: data.error.present ? data.error.value : this.error,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExecutionLogRow(')
          ..write('id: $id, ')
          ..write('skillId: $skillId, ')
          ..write('agentId: $agentId, ')
          ..write('workflowId: $workflowId, ')
          ..write('capability: $capability, ')
          ..write('params: $params, ')
          ..write('status: $status, ')
          ..write('output: $output, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, skillId, agentId, workflowId, capability,
      params, status, output, error, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExecutionLogRow &&
          other.id == this.id &&
          other.skillId == this.skillId &&
          other.agentId == this.agentId &&
          other.workflowId == this.workflowId &&
          other.capability == this.capability &&
          other.params == this.params &&
          other.status == this.status &&
          other.output == this.output &&
          other.error == this.error &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExecutionLogsCompanion extends UpdateCompanion<ExecutionLogRow> {
  final Value<int> id;
  final Value<int> skillId;
  final Value<int> agentId;
  final Value<int> workflowId;
  final Value<String> capability;
  final Value<String> params;
  final Value<String> status;
  final Value<String> output;
  final Value<String> error;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ExecutionLogsCompanion({
    this.id = const Value.absent(),
    this.skillId = const Value.absent(),
    this.agentId = const Value.absent(),
    this.workflowId = const Value.absent(),
    this.capability = const Value.absent(),
    this.params = const Value.absent(),
    this.status = const Value.absent(),
    this.output = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ExecutionLogsCompanion.insert({
    this.id = const Value.absent(),
    this.skillId = const Value.absent(),
    this.agentId = const Value.absent(),
    this.workflowId = const Value.absent(),
    this.capability = const Value.absent(),
    this.params = const Value.absent(),
    this.status = const Value.absent(),
    this.output = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<ExecutionLogRow> custom({
    Expression<int>? id,
    Expression<int>? skillId,
    Expression<int>? agentId,
    Expression<int>? workflowId,
    Expression<String>? capability,
    Expression<String>? params,
    Expression<String>? status,
    Expression<String>? output,
    Expression<String>? error,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (skillId != null) 'skill_id': skillId,
      if (agentId != null) 'agent_id': agentId,
      if (workflowId != null) 'workflow_id': workflowId,
      if (capability != null) 'capability': capability,
      if (params != null) 'params': params,
      if (status != null) 'status': status,
      if (output != null) 'output': output,
      if (error != null) 'error': error,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ExecutionLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? skillId,
      Value<int>? agentId,
      Value<int>? workflowId,
      Value<String>? capability,
      Value<String>? params,
      Value<String>? status,
      Value<String>? output,
      Value<String>? error,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ExecutionLogsCompanion(
      id: id ?? this.id,
      skillId: skillId ?? this.skillId,
      agentId: agentId ?? this.agentId,
      workflowId: workflowId ?? this.workflowId,
      capability: capability ?? this.capability,
      params: params ?? this.params,
      status: status ?? this.status,
      output: output ?? this.output,
      error: error ?? this.error,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<int>(skillId.value);
    }
    if (agentId.present) {
      map['agent_id'] = Variable<int>(agentId.value);
    }
    if (workflowId.present) {
      map['workflow_id'] = Variable<int>(workflowId.value);
    }
    if (capability.present) {
      map['capability'] = Variable<String>(capability.value);
    }
    if (params.present) {
      map['params'] = Variable<String>(params.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (output.present) {
      map['output'] = Variable<String>(output.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExecutionLogsCompanion(')
          ..write('id: $id, ')
          ..write('skillId: $skillId, ')
          ..write('agentId: $agentId, ')
          ..write('workflowId: $workflowId, ')
          ..write('capability: $capability, ')
          ..write('params: $params, ')
          ..write('status: $status, ')
          ..write('output: $output, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _agentIdMeta =
      const VerificationMeta('agentId');
  @override
  late final GeneratedColumn<int> agentId = GeneratedColumn<int>(
      'agent_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES agents (id)'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('新对话'));
  static const VerificationMeta _messagesJsonMeta =
      const VerificationMeta('messagesJson');
  @override
  late final GeneratedColumn<String> messagesJson = GeneratedColumn<String>(
      'messages_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, agentId, title, messagesJson, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<SessionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('agent_id')) {
      context.handle(_agentIdMeta,
          agentId.isAcceptableOrUnknown(data['agent_id']!, _agentIdMeta));
    } else if (isInserting) {
      context.missing(_agentIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('messages_json')) {
      context.handle(
          _messagesJsonMeta,
          messagesJson.isAcceptableOrUnknown(
              data['messages_json']!, _messagesJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      agentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}agent_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      messagesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}messages_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;
  final int agentId;
  final String title;
  final String messagesJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SessionRow(
      {required this.id,
      required this.agentId,
      required this.title,
      required this.messagesJson,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['agent_id'] = Variable<int>(agentId);
    map['title'] = Variable<String>(title);
    map['messages_json'] = Variable<String>(messagesJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      agentId: Value(agentId),
      title: Value(title),
      messagesJson: Value(messagesJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SessionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      agentId: serializer.fromJson<int>(json['agentId']),
      title: serializer.fromJson<String>(json['title']),
      messagesJson: serializer.fromJson<String>(json['messagesJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'agentId': serializer.toJson<int>(agentId),
      'title': serializer.toJson<String>(title),
      'messagesJson': serializer.toJson<String>(messagesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SessionRow copyWith(
          {int? id,
          int? agentId,
          String? title,
          String? messagesJson,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SessionRow(
        id: id ?? this.id,
        agentId: agentId ?? this.agentId,
        title: title ?? this.title,
        messagesJson: messagesJson ?? this.messagesJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      agentId: data.agentId.present ? data.agentId.value : this.agentId,
      title: data.title.present ? data.title.value : this.title,
      messagesJson: data.messagesJson.present
          ? data.messagesJson.value
          : this.messagesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('title: $title, ')
          ..write('messagesJson: $messagesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, agentId, title, messagesJson, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.agentId == this.agentId &&
          other.title == this.title &&
          other.messagesJson == this.messagesJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<int> agentId;
  final Value<String> title;
  final Value<String> messagesJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.agentId = const Value.absent(),
    this.title = const Value.absent(),
    this.messagesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int agentId,
    this.title = const Value.absent(),
    this.messagesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : agentId = Value(agentId);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<int>? agentId,
    Expression<String>? title,
    Expression<String>? messagesJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (agentId != null) 'agent_id': agentId,
      if (title != null) 'title': title,
      if (messagesJson != null) 'messages_json': messagesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SessionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? agentId,
      Value<String>? title,
      Value<String>? messagesJson,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SessionsCompanion(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      title: title ?? this.title,
      messagesJson: messagesJson ?? this.messagesJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (agentId.present) {
      map['agent_id'] = Variable<int>(agentId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (messagesJson.present) {
      map['messages_json'] = Variable<String>(messagesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('agentId: $agentId, ')
          ..write('title: $title, ')
          ..write('messagesJson: $messagesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AgentsTable agents = $AgentsTable(this);
  late final $ModelChannelsTable modelChannels = $ModelChannelsTable(this);
  late final $ModelCatalogTable modelCatalog = $ModelCatalogTable(this);
  late final $MemoryEntriesTable memoryEntries = $MemoryEntriesTable(this);
  late final $SkillsTable skills = $SkillsTable(this);
  late final $SkillUsageTable skillUsage = $SkillUsageTable(this);
  late final $SkillVersionsTable skillVersions = $SkillVersionsTable(this);
  late final $WorkflowsTable workflows = $WorkflowsTable(this);
  late final $ModelCallLogsTable modelCallLogs = $ModelCallLogsTable(this);
  late final $ExecutionLogsTable executionLogs = $ExecutionLogsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        agents,
        modelChannels,
        modelCatalog,
        memoryEntries,
        skills,
        skillUsage,
        skillVersions,
        workflows,
        modelCallLogs,
        executionLogs,
        sessions
      ];
}

typedef $$AgentsTableCreateCompanionBuilder = AgentsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String> role,
  Value<String> systemPrompt,
  Value<String> modelConfig,
  Value<String> memoryPolicy,
  Value<String> skillPolicy,
  Value<String> workflowPolicy,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$AgentsTableUpdateCompanionBuilder = AgentsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String> role,
  Value<String> systemPrompt,
  Value<String> modelConfig,
  Value<String> memoryPolicy,
  Value<String> skillPolicy,
  Value<String> workflowPolicy,
  Value<bool> enabled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$AgentsTableReferences
    extends BaseReferences<_$AppDatabase, $AgentsTable, AgentRow> {
  $$AgentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MemoryEntriesTable, List<MemoryEntryRow>>
      _memoryEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.memoryEntries,
              aliasName:
                  $_aliasNameGenerator(db.agents.id, db.memoryEntries.agentId));

  $$MemoryEntriesTableProcessedTableManager get memoryEntriesRefs {
    final manager = $$MemoryEntriesTableTableManager($_db, $_db.memoryEntries)
        .filter((f) => f.agentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_memoryEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SessionsTable, List<SessionRow>>
      _sessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.sessions,
          aliasName: $_aliasNameGenerator(db.agents.id, db.sessions.agentId));

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager($_db, $_db.sessions)
        .filter((f) => f.agentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AgentsTableFilterComposer
    extends Composer<_$AppDatabase, $AgentsTable> {
  $$AgentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get systemPrompt => $composableBuilder(
      column: $table.systemPrompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get modelConfig => $composableBuilder(
      column: $table.modelConfig, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memoryPolicy => $composableBuilder(
      column: $table.memoryPolicy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get skillPolicy => $composableBuilder(
      column: $table.skillPolicy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workflowPolicy => $composableBuilder(
      column: $table.workflowPolicy,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> memoryEntriesRefs(
      Expression<bool> Function($$MemoryEntriesTableFilterComposer f) f) {
    final $$MemoryEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memoryEntries,
        getReferencedColumn: (t) => t.agentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoryEntriesTableFilterComposer(
              $db: $db,
              $table: $db.memoryEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sessionsRefs(
      Expression<bool> Function($$SessionsTableFilterComposer f) f) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessions,
        getReferencedColumn: (t) => t.agentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionsTableFilterComposer(
              $db: $db,
              $table: $db.sessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AgentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AgentsTable> {
  $$AgentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get systemPrompt => $composableBuilder(
      column: $table.systemPrompt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get modelConfig => $composableBuilder(
      column: $table.modelConfig, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memoryPolicy => $composableBuilder(
      column: $table.memoryPolicy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get skillPolicy => $composableBuilder(
      column: $table.skillPolicy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workflowPolicy => $composableBuilder(
      column: $table.workflowPolicy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AgentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AgentsTable> {
  $$AgentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get systemPrompt => $composableBuilder(
      column: $table.systemPrompt, builder: (column) => column);

  GeneratedColumn<String> get modelConfig => $composableBuilder(
      column: $table.modelConfig, builder: (column) => column);

  GeneratedColumn<String> get memoryPolicy => $composableBuilder(
      column: $table.memoryPolicy, builder: (column) => column);

  GeneratedColumn<String> get skillPolicy => $composableBuilder(
      column: $table.skillPolicy, builder: (column) => column);

  GeneratedColumn<String> get workflowPolicy => $composableBuilder(
      column: $table.workflowPolicy, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> memoryEntriesRefs<T extends Object>(
      Expression<T> Function($$MemoryEntriesTableAnnotationComposer a) f) {
    final $$MemoryEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memoryEntries,
        getReferencedColumn: (t) => t.agentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoryEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.memoryEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
      Expression<T> Function($$SessionsTableAnnotationComposer a) f) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessions,
        getReferencedColumn: (t) => t.agentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.sessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AgentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AgentsTable,
    AgentRow,
    $$AgentsTableFilterComposer,
    $$AgentsTableOrderingComposer,
    $$AgentsTableAnnotationComposer,
    $$AgentsTableCreateCompanionBuilder,
    $$AgentsTableUpdateCompanionBuilder,
    (AgentRow, $$AgentsTableReferences),
    AgentRow,
    PrefetchHooks Function({bool memoryEntriesRefs, bool sessionsRefs})> {
  $$AgentsTableTableManager(_$AppDatabase db, $AgentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> systemPrompt = const Value.absent(),
            Value<String> modelConfig = const Value.absent(),
            Value<String> memoryPolicy = const Value.absent(),
            Value<String> skillPolicy = const Value.absent(),
            Value<String> workflowPolicy = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentsCompanion(
            id: id,
            name: name,
            description: description,
            role: role,
            systemPrompt: systemPrompt,
            modelConfig: modelConfig,
            memoryPolicy: memoryPolicy,
            skillPolicy: skillPolicy,
            workflowPolicy: workflowPolicy,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> description = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> systemPrompt = const Value.absent(),
            Value<String> modelConfig = const Value.absent(),
            Value<String> memoryPolicy = const Value.absent(),
            Value<String> skillPolicy = const Value.absent(),
            Value<String> workflowPolicy = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AgentsCompanion.insert(
            id: id,
            name: name,
            description: description,
            role: role,
            systemPrompt: systemPrompt,
            modelConfig: modelConfig,
            memoryPolicy: memoryPolicy,
            skillPolicy: skillPolicy,
            workflowPolicy: workflowPolicy,
            enabled: enabled,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$AgentsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {memoryEntriesRefs = false, sessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (memoryEntriesRefs) db.memoryEntries,
                if (sessionsRefs) db.sessions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (memoryEntriesRefs)
                    await $_getPrefetchedData<AgentRow, $AgentsTable,
                            MemoryEntryRow>(
                        currentTable: table,
                        referencedTable:
                            $$AgentsTableReferences._memoryEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AgentsTableReferences(db, table, p0)
                                .memoryEntriesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.agentId == item.id),
                        typedResults: items),
                  if (sessionsRefs)
                    await $_getPrefetchedData<AgentRow, $AgentsTable,
                            SessionRow>(
                        currentTable: table,
                        referencedTable:
                            $$AgentsTableReferences._sessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AgentsTableReferences(db, table, p0).sessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.agentId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AgentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AgentsTable,
    AgentRow,
    $$AgentsTableFilterComposer,
    $$AgentsTableOrderingComposer,
    $$AgentsTableAnnotationComposer,
    $$AgentsTableCreateCompanionBuilder,
    $$AgentsTableUpdateCompanionBuilder,
    (AgentRow, $$AgentsTableReferences),
    AgentRow,
    PrefetchHooks Function({bool memoryEntriesRefs, bool sessionsRefs})>;
typedef $$ModelChannelsTableCreateCompanionBuilder = ModelChannelsCompanion
    Function({
  Value<int> id,
  required String name,
  required String type,
  Value<String> baseUrl,
  Value<String> apiKeyRef,
  Value<bool> enabled,
  Value<int> priority,
  Value<int> timeoutSeconds,
  Value<int> maxRetries,
  Value<String> headers,
  Value<String> extraBody,
  Value<String> disabledParams,
  Value<String> lastTestStatus,
  Value<String> lastTestMessage,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ModelChannelsTableUpdateCompanionBuilder = ModelChannelsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
  Value<String> baseUrl,
  Value<String> apiKeyRef,
  Value<bool> enabled,
  Value<int> priority,
  Value<int> timeoutSeconds,
  Value<int> maxRetries,
  Value<String> headers,
  Value<String> extraBody,
  Value<String> disabledParams,
  Value<String> lastTestStatus,
  Value<String> lastTestMessage,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ModelChannelsTableReferences extends BaseReferences<_$AppDatabase,
    $ModelChannelsTable, ModelChannelRow> {
  $$ModelChannelsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ModelCatalogTable, List<ModelCatalogRow>>
      _modelCatalogRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.modelCatalog,
              aliasName: $_aliasNameGenerator(
                  db.modelChannels.id, db.modelCatalog.channelId));

  $$ModelCatalogTableProcessedTableManager get modelCatalogRefs {
    final manager = $$ModelCatalogTableTableManager($_db, $_db.modelCatalog)
        .filter((f) => f.channelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_modelCatalogRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ModelChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelChannelsTable> {
  $$ModelChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseUrl => $composableBuilder(
      column: $table.baseUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get apiKeyRef => $composableBuilder(
      column: $table.apiKeyRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timeoutSeconds => $composableBuilder(
      column: $table.timeoutSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get headers => $composableBuilder(
      column: $table.headers, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get extraBody => $composableBuilder(
      column: $table.extraBody, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get disabledParams => $composableBuilder(
      column: $table.disabledParams,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> modelCatalogRefs(
      Expression<bool> Function($$ModelCatalogTableFilterComposer f) f) {
    final $$ModelCatalogTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.modelCatalog,
        getReferencedColumn: (t) => t.channelId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ModelCatalogTableFilterComposer(
              $db: $db,
              $table: $db.modelCatalog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ModelChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelChannelsTable> {
  $$ModelChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseUrl => $composableBuilder(
      column: $table.baseUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get apiKeyRef => $composableBuilder(
      column: $table.apiKeyRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timeoutSeconds => $composableBuilder(
      column: $table.timeoutSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get headers => $composableBuilder(
      column: $table.headers, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get extraBody => $composableBuilder(
      column: $table.extraBody, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get disabledParams => $composableBuilder(
      column: $table.disabledParams,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ModelChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelChannelsTable> {
  $$ModelChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get apiKeyRef =>
      $composableBuilder(column: $table.apiKeyRef, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get timeoutSeconds => $composableBuilder(
      column: $table.timeoutSeconds, builder: (column) => column);

  GeneratedColumn<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => column);

  GeneratedColumn<String> get headers =>
      $composableBuilder(column: $table.headers, builder: (column) => column);

  GeneratedColumn<String> get extraBody =>
      $composableBuilder(column: $table.extraBody, builder: (column) => column);

  GeneratedColumn<String> get disabledParams => $composableBuilder(
      column: $table.disabledParams, builder: (column) => column);

  GeneratedColumn<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus, builder: (column) => column);

  GeneratedColumn<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> modelCatalogRefs<T extends Object>(
      Expression<T> Function($$ModelCatalogTableAnnotationComposer a) f) {
    final $$ModelCatalogTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.modelCatalog,
        getReferencedColumn: (t) => t.channelId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ModelCatalogTableAnnotationComposer(
              $db: $db,
              $table: $db.modelCatalog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ModelChannelsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ModelChannelsTable,
    ModelChannelRow,
    $$ModelChannelsTableFilterComposer,
    $$ModelChannelsTableOrderingComposer,
    $$ModelChannelsTableAnnotationComposer,
    $$ModelChannelsTableCreateCompanionBuilder,
    $$ModelChannelsTableUpdateCompanionBuilder,
    (ModelChannelRow, $$ModelChannelsTableReferences),
    ModelChannelRow,
    PrefetchHooks Function({bool modelCatalogRefs})> {
  $$ModelChannelsTableTableManager(_$AppDatabase db, $ModelChannelsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> baseUrl = const Value.absent(),
            Value<String> apiKeyRef = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> timeoutSeconds = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<String> headers = const Value.absent(),
            Value<String> extraBody = const Value.absent(),
            Value<String> disabledParams = const Value.absent(),
            Value<String> lastTestStatus = const Value.absent(),
            Value<String> lastTestMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ModelChannelsCompanion(
            id: id,
            name: name,
            type: type,
            baseUrl: baseUrl,
            apiKeyRef: apiKeyRef,
            enabled: enabled,
            priority: priority,
            timeoutSeconds: timeoutSeconds,
            maxRetries: maxRetries,
            headers: headers,
            extraBody: extraBody,
            disabledParams: disabledParams,
            lastTestStatus: lastTestStatus,
            lastTestMessage: lastTestMessage,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String type,
            Value<String> baseUrl = const Value.absent(),
            Value<String> apiKeyRef = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> timeoutSeconds = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<String> headers = const Value.absent(),
            Value<String> extraBody = const Value.absent(),
            Value<String> disabledParams = const Value.absent(),
            Value<String> lastTestStatus = const Value.absent(),
            Value<String> lastTestMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ModelChannelsCompanion.insert(
            id: id,
            name: name,
            type: type,
            baseUrl: baseUrl,
            apiKeyRef: apiKeyRef,
            enabled: enabled,
            priority: priority,
            timeoutSeconds: timeoutSeconds,
            maxRetries: maxRetries,
            headers: headers,
            extraBody: extraBody,
            disabledParams: disabledParams,
            lastTestStatus: lastTestStatus,
            lastTestMessage: lastTestMessage,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ModelChannelsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({modelCatalogRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (modelCatalogRefs) db.modelCatalog],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (modelCatalogRefs)
                    await $_getPrefetchedData<ModelChannelRow,
                            $ModelChannelsTable, ModelCatalogRow>(
                        currentTable: table,
                        referencedTable: $$ModelChannelsTableReferences
                            ._modelCatalogRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ModelChannelsTableReferences(db, table, p0)
                                .modelCatalogRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.channelId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ModelChannelsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ModelChannelsTable,
    ModelChannelRow,
    $$ModelChannelsTableFilterComposer,
    $$ModelChannelsTableOrderingComposer,
    $$ModelChannelsTableAnnotationComposer,
    $$ModelChannelsTableCreateCompanionBuilder,
    $$ModelChannelsTableUpdateCompanionBuilder,
    (ModelChannelRow, $$ModelChannelsTableReferences),
    ModelChannelRow,
    PrefetchHooks Function({bool modelCatalogRefs})>;
typedef $$ModelCatalogTableCreateCompanionBuilder = ModelCatalogCompanion
    Function({
  Value<int> id,
  required int channelId,
  required String providerModelId,
  Value<String> displayName,
  Value<bool> enabled,
  Value<String> capabilities,
  Value<String> limits,
  Value<String> defaultParams,
  Value<String> source,
  Value<String> lastTestStatus,
  Value<String> lastTestMessage,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ModelCatalogTableUpdateCompanionBuilder = ModelCatalogCompanion
    Function({
  Value<int> id,
  Value<int> channelId,
  Value<String> providerModelId,
  Value<String> displayName,
  Value<bool> enabled,
  Value<String> capabilities,
  Value<String> limits,
  Value<String> defaultParams,
  Value<String> source,
  Value<String> lastTestStatus,
  Value<String> lastTestMessage,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$ModelCatalogTableReferences
    extends BaseReferences<_$AppDatabase, $ModelCatalogTable, ModelCatalogRow> {
  $$ModelCatalogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ModelChannelsTable _channelIdTable(_$AppDatabase db) =>
      db.modelChannels.createAlias(
          $_aliasNameGenerator(db.modelCatalog.channelId, db.modelChannels.id));

  $$ModelChannelsTableProcessedTableManager get channelId {
    final $_column = $_itemColumn<int>('channel_id')!;

    final manager = $$ModelChannelsTableTableManager($_db, $_db.modelChannels)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_channelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ModelCatalogTableFilterComposer
    extends Composer<_$AppDatabase, $ModelCatalogTable> {
  $$ModelCatalogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get providerModelId => $composableBuilder(
      column: $table.providerModelId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get capabilities => $composableBuilder(
      column: $table.capabilities, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get limits => $composableBuilder(
      column: $table.limits, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultParams => $composableBuilder(
      column: $table.defaultParams, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$ModelChannelsTableFilterComposer get channelId {
    final $$ModelChannelsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.channelId,
        referencedTable: $db.modelChannels,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ModelChannelsTableFilterComposer(
              $db: $db,
              $table: $db.modelChannels,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ModelCatalogTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelCatalogTable> {
  $$ModelCatalogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get providerModelId => $composableBuilder(
      column: $table.providerModelId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get limits => $composableBuilder(
      column: $table.limits, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultParams => $composableBuilder(
      column: $table.defaultParams,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$ModelChannelsTableOrderingComposer get channelId {
    final $$ModelChannelsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.channelId,
        referencedTable: $db.modelChannels,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ModelChannelsTableOrderingComposer(
              $db: $db,
              $table: $db.modelChannels,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ModelCatalogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelCatalogTable> {
  $$ModelCatalogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerModelId => $composableBuilder(
      column: $table.providerModelId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get capabilities => $composableBuilder(
      column: $table.capabilities, builder: (column) => column);

  GeneratedColumn<String> get limits =>
      $composableBuilder(column: $table.limits, builder: (column) => column);

  GeneratedColumn<String> get defaultParams => $composableBuilder(
      column: $table.defaultParams, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get lastTestStatus => $composableBuilder(
      column: $table.lastTestStatus, builder: (column) => column);

  GeneratedColumn<String> get lastTestMessage => $composableBuilder(
      column: $table.lastTestMessage, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ModelChannelsTableAnnotationComposer get channelId {
    final $$ModelChannelsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.channelId,
        referencedTable: $db.modelChannels,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ModelChannelsTableAnnotationComposer(
              $db: $db,
              $table: $db.modelChannels,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ModelCatalogTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ModelCatalogTable,
    ModelCatalogRow,
    $$ModelCatalogTableFilterComposer,
    $$ModelCatalogTableOrderingComposer,
    $$ModelCatalogTableAnnotationComposer,
    $$ModelCatalogTableCreateCompanionBuilder,
    $$ModelCatalogTableUpdateCompanionBuilder,
    (ModelCatalogRow, $$ModelCatalogTableReferences),
    ModelCatalogRow,
    PrefetchHooks Function({bool channelId})> {
  $$ModelCatalogTableTableManager(_$AppDatabase db, $ModelCatalogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelCatalogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelCatalogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelCatalogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> channelId = const Value.absent(),
            Value<String> providerModelId = const Value.absent(),
            Value<String> displayName = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> capabilities = const Value.absent(),
            Value<String> limits = const Value.absent(),
            Value<String> defaultParams = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String> lastTestStatus = const Value.absent(),
            Value<String> lastTestMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ModelCatalogCompanion(
            id: id,
            channelId: channelId,
            providerModelId: providerModelId,
            displayName: displayName,
            enabled: enabled,
            capabilities: capabilities,
            limits: limits,
            defaultParams: defaultParams,
            source: source,
            lastTestStatus: lastTestStatus,
            lastTestMessage: lastTestMessage,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int channelId,
            required String providerModelId,
            Value<String> displayName = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> capabilities = const Value.absent(),
            Value<String> limits = const Value.absent(),
            Value<String> defaultParams = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String> lastTestStatus = const Value.absent(),
            Value<String> lastTestMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ModelCatalogCompanion.insert(
            id: id,
            channelId: channelId,
            providerModelId: providerModelId,
            displayName: displayName,
            enabled: enabled,
            capabilities: capabilities,
            limits: limits,
            defaultParams: defaultParams,
            source: source,
            lastTestStatus: lastTestStatus,
            lastTestMessage: lastTestMessage,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ModelCatalogTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({channelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (channelId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.channelId,
                    referencedTable:
                        $$ModelCatalogTableReferences._channelIdTable(db),
                    referencedColumn:
                        $$ModelCatalogTableReferences._channelIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ModelCatalogTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ModelCatalogTable,
    ModelCatalogRow,
    $$ModelCatalogTableFilterComposer,
    $$ModelCatalogTableOrderingComposer,
    $$ModelCatalogTableAnnotationComposer,
    $$ModelCatalogTableCreateCompanionBuilder,
    $$ModelCatalogTableUpdateCompanionBuilder,
    (ModelCatalogRow, $$ModelCatalogTableReferences),
    ModelCatalogRow,
    PrefetchHooks Function({bool channelId})>;
typedef $$MemoryEntriesTableCreateCompanionBuilder = MemoryEntriesCompanion
    Function({
  Value<int> id,
  required int agentId,
  required String level,
  required String title,
  Value<String> filePath,
  Value<String> summary,
  Value<String> type,
  Value<String> tags,
  Value<int> importance,
  Value<String> status,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$MemoryEntriesTableUpdateCompanionBuilder = MemoryEntriesCompanion
    Function({
  Value<int> id,
  Value<int> agentId,
  Value<String> level,
  Value<String> title,
  Value<String> filePath,
  Value<String> summary,
  Value<String> type,
  Value<String> tags,
  Value<int> importance,
  Value<String> status,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$MemoryEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $MemoryEntriesTable, MemoryEntryRow> {
  $$MemoryEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $AgentsTable _agentIdTable(_$AppDatabase db) => db.agents.createAlias(
      $_aliasNameGenerator(db.memoryEntries.agentId, db.agents.id));

  $$AgentsTableProcessedTableManager get agentId {
    final $_column = $_itemColumn<int>('agent_id')!;

    final manager = $$AgentsTableTableManager($_db, $_db.agents)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_agentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MemoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MemoryEntriesTable> {
  $$MemoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AgentsTableFilterComposer get agentId {
    final $$AgentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableFilterComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoryEntriesTable> {
  $$MemoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AgentsTableOrderingComposer get agentId {
    final $$AgentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableOrderingComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoryEntriesTable> {
  $$MemoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<int> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AgentsTableAnnotationComposer get agentId {
    final $$AgentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableAnnotationComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MemoryEntriesTable,
    MemoryEntryRow,
    $$MemoryEntriesTableFilterComposer,
    $$MemoryEntriesTableOrderingComposer,
    $$MemoryEntriesTableAnnotationComposer,
    $$MemoryEntriesTableCreateCompanionBuilder,
    $$MemoryEntriesTableUpdateCompanionBuilder,
    (MemoryEntryRow, $$MemoryEntriesTableReferences),
    MemoryEntryRow,
    PrefetchHooks Function({bool agentId})> {
  $$MemoryEntriesTableTableManager(_$AppDatabase db, $MemoryEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<String> level = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<int> importance = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MemoryEntriesCompanion(
            id: id,
            agentId: agentId,
            level: level,
            title: title,
            filePath: filePath,
            summary: summary,
            type: type,
            tags: tags,
            importance: importance,
            status: status,
            source: source,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int agentId,
            required String level,
            required String title,
            Value<String> filePath = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<int> importance = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MemoryEntriesCompanion.insert(
            id: id,
            agentId: agentId,
            level: level,
            title: title,
            filePath: filePath,
            summary: summary,
            type: type,
            tags: tags,
            importance: importance,
            status: status,
            source: source,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MemoryEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({agentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (agentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.agentId,
                    referencedTable:
                        $$MemoryEntriesTableReferences._agentIdTable(db),
                    referencedColumn:
                        $$MemoryEntriesTableReferences._agentIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MemoryEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MemoryEntriesTable,
    MemoryEntryRow,
    $$MemoryEntriesTableFilterComposer,
    $$MemoryEntriesTableOrderingComposer,
    $$MemoryEntriesTableAnnotationComposer,
    $$MemoryEntriesTableCreateCompanionBuilder,
    $$MemoryEntriesTableUpdateCompanionBuilder,
    (MemoryEntryRow, $$MemoryEntriesTableReferences),
    MemoryEntryRow,
    PrefetchHooks Function({bool agentId})>;
typedef $$SkillsTableCreateCompanionBuilder = SkillsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  required String type,
  Value<int> currentVersion,
  Value<String> parametersSchema,
  Value<String> executionSteps,
  Value<String> permissionScope,
  Value<String> riskLevel,
  Value<String> confirmPolicy,
  Value<bool> enabled,
  Value<String> status,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$SkillsTableUpdateCompanionBuilder = SkillsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String> type,
  Value<int> currentVersion,
  Value<String> parametersSchema,
  Value<String> executionSteps,
  Value<String> permissionScope,
  Value<String> riskLevel,
  Value<String> confirmPolicy,
  Value<bool> enabled,
  Value<String> status,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$SkillsTableReferences
    extends BaseReferences<_$AppDatabase, $SkillsTable, SkillRow> {
  $$SkillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SkillUsageTable, List<SkillUsageRow>>
      _skillUsageRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.skillUsage,
          aliasName: $_aliasNameGenerator(db.skills.id, db.skillUsage.skillId));

  $$SkillUsageTableProcessedTableManager get skillUsageRefs {
    final manager = $$SkillUsageTableTableManager($_db, $_db.skillUsage)
        .filter((f) => f.skillId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_skillUsageRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SkillVersionsTable, List<SkillVersionRow>>
      _skillVersionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.skillVersions,
              aliasName:
                  $_aliasNameGenerator(db.skills.id, db.skillVersions.skillId));

  $$SkillVersionsTableProcessedTableManager get skillVersionsRefs {
    final manager = $$SkillVersionsTableTableManager($_db, $_db.skillVersions)
        .filter((f) => f.skillId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_skillVersionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SkillsTableFilterComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentVersion => $composableBuilder(
      column: $table.currentVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> skillUsageRefs(
      Expression<bool> Function($$SkillUsageTableFilterComposer f) f) {
    final $$SkillUsageTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.skillUsage,
        getReferencedColumn: (t) => t.skillId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillUsageTableFilterComposer(
              $db: $db,
              $table: $db.skillUsage,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> skillVersionsRefs(
      Expression<bool> Function($$SkillVersionsTableFilterComposer f) f) {
    final $$SkillVersionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.skillVersions,
        getReferencedColumn: (t) => t.skillId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillVersionsTableFilterComposer(
              $db: $db,
              $table: $db.skillVersions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentVersion => $composableBuilder(
      column: $table.currentVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get currentVersion => $composableBuilder(
      column: $table.currentVersion, builder: (column) => column);

  GeneratedColumn<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema, builder: (column) => column);

  GeneratedColumn<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps, builder: (column) => column);

  GeneratedColumn<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope, builder: (column) => column);

  GeneratedColumn<String> get riskLevel =>
      $composableBuilder(column: $table.riskLevel, builder: (column) => column);

  GeneratedColumn<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> skillUsageRefs<T extends Object>(
      Expression<T> Function($$SkillUsageTableAnnotationComposer a) f) {
    final $$SkillUsageTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.skillUsage,
        getReferencedColumn: (t) => t.skillId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillUsageTableAnnotationComposer(
              $db: $db,
              $table: $db.skillUsage,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> skillVersionsRefs<T extends Object>(
      Expression<T> Function($$SkillVersionsTableAnnotationComposer a) f) {
    final $$SkillVersionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.skillVersions,
        getReferencedColumn: (t) => t.skillId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillVersionsTableAnnotationComposer(
              $db: $db,
              $table: $db.skillVersions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SkillsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SkillsTable,
    SkillRow,
    $$SkillsTableFilterComposer,
    $$SkillsTableOrderingComposer,
    $$SkillsTableAnnotationComposer,
    $$SkillsTableCreateCompanionBuilder,
    $$SkillsTableUpdateCompanionBuilder,
    (SkillRow, $$SkillsTableReferences),
    SkillRow,
    PrefetchHooks Function({bool skillUsageRefs, bool skillVersionsRefs})> {
  $$SkillsTableTableManager(_$AppDatabase db, $SkillsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int> currentVersion = const Value.absent(),
            Value<String> parametersSchema = const Value.absent(),
            Value<String> executionSteps = const Value.absent(),
            Value<String> permissionScope = const Value.absent(),
            Value<String> riskLevel = const Value.absent(),
            Value<String> confirmPolicy = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SkillsCompanion(
            id: id,
            name: name,
            description: description,
            type: type,
            currentVersion: currentVersion,
            parametersSchema: parametersSchema,
            executionSteps: executionSteps,
            permissionScope: permissionScope,
            riskLevel: riskLevel,
            confirmPolicy: confirmPolicy,
            enabled: enabled,
            status: status,
            createdBy: createdBy,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> description = const Value.absent(),
            required String type,
            Value<int> currentVersion = const Value.absent(),
            Value<String> parametersSchema = const Value.absent(),
            Value<String> executionSteps = const Value.absent(),
            Value<String> permissionScope = const Value.absent(),
            Value<String> riskLevel = const Value.absent(),
            Value<String> confirmPolicy = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SkillsCompanion.insert(
            id: id,
            name: name,
            description: description,
            type: type,
            currentVersion: currentVersion,
            parametersSchema: parametersSchema,
            executionSteps: executionSteps,
            permissionScope: permissionScope,
            riskLevel: riskLevel,
            confirmPolicy: confirmPolicy,
            enabled: enabled,
            status: status,
            createdBy: createdBy,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SkillsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {skillUsageRefs = false, skillVersionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (skillUsageRefs) db.skillUsage,
                if (skillVersionsRefs) db.skillVersions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (skillUsageRefs)
                    await $_getPrefetchedData<SkillRow, $SkillsTable,
                            SkillUsageRow>(
                        currentTable: table,
                        referencedTable:
                            $$SkillsTableReferences._skillUsageRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SkillsTableReferences(db, table, p0)
                                .skillUsageRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.skillId == item.id),
                        typedResults: items),
                  if (skillVersionsRefs)
                    await $_getPrefetchedData<SkillRow, $SkillsTable,
                            SkillVersionRow>(
                        currentTable: table,
                        referencedTable:
                            $$SkillsTableReferences._skillVersionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SkillsTableReferences(db, table, p0)
                                .skillVersionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.skillId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SkillsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SkillsTable,
    SkillRow,
    $$SkillsTableFilterComposer,
    $$SkillsTableOrderingComposer,
    $$SkillsTableAnnotationComposer,
    $$SkillsTableCreateCompanionBuilder,
    $$SkillsTableUpdateCompanionBuilder,
    (SkillRow, $$SkillsTableReferences),
    SkillRow,
    PrefetchHooks Function({bool skillUsageRefs, bool skillVersionsRefs})>;
typedef $$SkillUsageTableCreateCompanionBuilder = SkillUsageCompanion Function({
  Value<int> skillId,
  required String name,
  required String purpose,
  required String type,
  required String riskLevel,
  Value<bool> enabled,
  Value<String> tags,
  Value<String> agentScope,
  Value<DateTime> updatedAt,
});
typedef $$SkillUsageTableUpdateCompanionBuilder = SkillUsageCompanion Function({
  Value<int> skillId,
  Value<String> name,
  Value<String> purpose,
  Value<String> type,
  Value<String> riskLevel,
  Value<bool> enabled,
  Value<String> tags,
  Value<String> agentScope,
  Value<DateTime> updatedAt,
});

final class $$SkillUsageTableReferences
    extends BaseReferences<_$AppDatabase, $SkillUsageTable, SkillUsageRow> {
  $$SkillUsageTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SkillsTable _skillIdTable(_$AppDatabase db) => db.skills
      .createAlias($_aliasNameGenerator(db.skillUsage.skillId, db.skills.id));

  $$SkillsTableProcessedTableManager get skillId {
    final $_column = $_itemColumn<int>('skill_id')!;

    final manager = $$SkillsTableTableManager($_db, $_db.skills)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_skillIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SkillUsageTableFilterComposer
    extends Composer<_$AppDatabase, $SkillUsageTable> {
  $$SkillUsageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get agentScope => $composableBuilder(
      column: $table.agentScope, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$SkillsTableFilterComposer get skillId {
    final $$SkillsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableFilterComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillUsageTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillUsageTable> {
  $$SkillUsageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get agentScope => $composableBuilder(
      column: $table.agentScope, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$SkillsTableOrderingComposer get skillId {
    final $$SkillsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableOrderingComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillUsageTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillUsageTable> {
  $$SkillUsageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get riskLevel =>
      $composableBuilder(column: $table.riskLevel, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get agentScope => $composableBuilder(
      column: $table.agentScope, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SkillsTableAnnotationComposer get skillId {
    final $$SkillsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableAnnotationComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillUsageTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SkillUsageTable,
    SkillUsageRow,
    $$SkillUsageTableFilterComposer,
    $$SkillUsageTableOrderingComposer,
    $$SkillUsageTableAnnotationComposer,
    $$SkillUsageTableCreateCompanionBuilder,
    $$SkillUsageTableUpdateCompanionBuilder,
    (SkillUsageRow, $$SkillUsageTableReferences),
    SkillUsageRow,
    PrefetchHooks Function({bool skillId})> {
  $$SkillUsageTableTableManager(_$AppDatabase db, $SkillUsageTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillUsageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillUsageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillUsageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> skillId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> purpose = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> riskLevel = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String> agentScope = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SkillUsageCompanion(
            skillId: skillId,
            name: name,
            purpose: purpose,
            type: type,
            riskLevel: riskLevel,
            enabled: enabled,
            tags: tags,
            agentScope: agentScope,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> skillId = const Value.absent(),
            required String name,
            required String purpose,
            required String type,
            required String riskLevel,
            Value<bool> enabled = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String> agentScope = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SkillUsageCompanion.insert(
            skillId: skillId,
            name: name,
            purpose: purpose,
            type: type,
            riskLevel: riskLevel,
            enabled: enabled,
            tags: tags,
            agentScope: agentScope,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SkillUsageTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({skillId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (skillId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.skillId,
                    referencedTable:
                        $$SkillUsageTableReferences._skillIdTable(db),
                    referencedColumn:
                        $$SkillUsageTableReferences._skillIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SkillUsageTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SkillUsageTable,
    SkillUsageRow,
    $$SkillUsageTableFilterComposer,
    $$SkillUsageTableOrderingComposer,
    $$SkillUsageTableAnnotationComposer,
    $$SkillUsageTableCreateCompanionBuilder,
    $$SkillUsageTableUpdateCompanionBuilder,
    (SkillUsageRow, $$SkillUsageTableReferences),
    SkillUsageRow,
    PrefetchHooks Function({bool skillId})>;
typedef $$SkillVersionsTableCreateCompanionBuilder = SkillVersionsCompanion
    Function({
  Value<int> id,
  required int skillId,
  required int version,
  Value<String> purpose,
  Value<String> parametersSchema,
  Value<String> executionSteps,
  Value<String> permissionScope,
  Value<String> riskLevel,
  Value<String> confirmPolicy,
  Value<String> changeReason,
  Value<String> createdBy,
  Value<DateTime> createdAt,
});
typedef $$SkillVersionsTableUpdateCompanionBuilder = SkillVersionsCompanion
    Function({
  Value<int> id,
  Value<int> skillId,
  Value<int> version,
  Value<String> purpose,
  Value<String> parametersSchema,
  Value<String> executionSteps,
  Value<String> permissionScope,
  Value<String> riskLevel,
  Value<String> confirmPolicy,
  Value<String> changeReason,
  Value<String> createdBy,
  Value<DateTime> createdAt,
});

final class $$SkillVersionsTableReferences extends BaseReferences<_$AppDatabase,
    $SkillVersionsTable, SkillVersionRow> {
  $$SkillVersionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SkillsTable _skillIdTable(_$AppDatabase db) => db.skills.createAlias(
      $_aliasNameGenerator(db.skillVersions.skillId, db.skills.id));

  $$SkillsTableProcessedTableManager get skillId {
    final $_column = $_itemColumn<int>('skill_id')!;

    final manager = $$SkillsTableTableManager($_db, $_db.skills)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_skillIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SkillVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $SkillVersionsTable> {
  $$SkillVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get changeReason => $composableBuilder(
      column: $table.changeReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$SkillsTableFilterComposer get skillId {
    final $$SkillsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableFilterComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillVersionsTable> {
  $$SkillVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get riskLevel => $composableBuilder(
      column: $table.riskLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get changeReason => $composableBuilder(
      column: $table.changeReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$SkillsTableOrderingComposer get skillId {
    final $$SkillsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableOrderingComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillVersionsTable> {
  $$SkillVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get parametersSchema => $composableBuilder(
      column: $table.parametersSchema, builder: (column) => column);

  GeneratedColumn<String> get executionSteps => $composableBuilder(
      column: $table.executionSteps, builder: (column) => column);

  GeneratedColumn<String> get permissionScope => $composableBuilder(
      column: $table.permissionScope, builder: (column) => column);

  GeneratedColumn<String> get riskLevel =>
      $composableBuilder(column: $table.riskLevel, builder: (column) => column);

  GeneratedColumn<String> get confirmPolicy => $composableBuilder(
      column: $table.confirmPolicy, builder: (column) => column);

  GeneratedColumn<String> get changeReason => $composableBuilder(
      column: $table.changeReason, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SkillsTableAnnotationComposer get skillId {
    final $$SkillsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.skillId,
        referencedTable: $db.skills,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SkillsTableAnnotationComposer(
              $db: $db,
              $table: $db.skills,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SkillVersionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SkillVersionsTable,
    SkillVersionRow,
    $$SkillVersionsTableFilterComposer,
    $$SkillVersionsTableOrderingComposer,
    $$SkillVersionsTableAnnotationComposer,
    $$SkillVersionsTableCreateCompanionBuilder,
    $$SkillVersionsTableUpdateCompanionBuilder,
    (SkillVersionRow, $$SkillVersionsTableReferences),
    SkillVersionRow,
    PrefetchHooks Function({bool skillId})> {
  $$SkillVersionsTableTableManager(_$AppDatabase db, $SkillVersionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> skillId = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> purpose = const Value.absent(),
            Value<String> parametersSchema = const Value.absent(),
            Value<String> executionSteps = const Value.absent(),
            Value<String> permissionScope = const Value.absent(),
            Value<String> riskLevel = const Value.absent(),
            Value<String> confirmPolicy = const Value.absent(),
            Value<String> changeReason = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SkillVersionsCompanion(
            id: id,
            skillId: skillId,
            version: version,
            purpose: purpose,
            parametersSchema: parametersSchema,
            executionSteps: executionSteps,
            permissionScope: permissionScope,
            riskLevel: riskLevel,
            confirmPolicy: confirmPolicy,
            changeReason: changeReason,
            createdBy: createdBy,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int skillId,
            required int version,
            Value<String> purpose = const Value.absent(),
            Value<String> parametersSchema = const Value.absent(),
            Value<String> executionSteps = const Value.absent(),
            Value<String> permissionScope = const Value.absent(),
            Value<String> riskLevel = const Value.absent(),
            Value<String> confirmPolicy = const Value.absent(),
            Value<String> changeReason = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SkillVersionsCompanion.insert(
            id: id,
            skillId: skillId,
            version: version,
            purpose: purpose,
            parametersSchema: parametersSchema,
            executionSteps: executionSteps,
            permissionScope: permissionScope,
            riskLevel: riskLevel,
            confirmPolicy: confirmPolicy,
            changeReason: changeReason,
            createdBy: createdBy,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SkillVersionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({skillId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (skillId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.skillId,
                    referencedTable:
                        $$SkillVersionsTableReferences._skillIdTable(db),
                    referencedColumn:
                        $$SkillVersionsTableReferences._skillIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SkillVersionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SkillVersionsTable,
    SkillVersionRow,
    $$SkillVersionsTableFilterComposer,
    $$SkillVersionsTableOrderingComposer,
    $$SkillVersionsTableAnnotationComposer,
    $$SkillVersionsTableCreateCompanionBuilder,
    $$SkillVersionsTableUpdateCompanionBuilder,
    (SkillVersionRow, $$SkillVersionsTableReferences),
    SkillVersionRow,
    PrefetchHooks Function({bool skillId})>;
typedef $$WorkflowsTableCreateCompanionBuilder = WorkflowsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> description,
  Value<String> triggerRule,
  required String steps,
  Value<String> requiredConfirmations,
  Value<bool> enabled,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$WorkflowsTableUpdateCompanionBuilder = WorkflowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> description,
  Value<String> triggerRule,
  Value<String> steps,
  Value<String> requiredConfirmations,
  Value<bool> enabled,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$WorkflowsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkflowsTable> {
  $$WorkflowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get triggerRule => $composableBuilder(
      column: $table.triggerRule, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get steps => $composableBuilder(
      column: $table.steps, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requiredConfirmations => $composableBuilder(
      column: $table.requiredConfirmations,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$WorkflowsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkflowsTable> {
  $$WorkflowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get triggerRule => $composableBuilder(
      column: $table.triggerRule, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get steps => $composableBuilder(
      column: $table.steps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requiredConfirmations => $composableBuilder(
      column: $table.requiredConfirmations,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$WorkflowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkflowsTable> {
  $$WorkflowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get triggerRule => $composableBuilder(
      column: $table.triggerRule, builder: (column) => column);

  GeneratedColumn<String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get requiredConfirmations => $composableBuilder(
      column: $table.requiredConfirmations, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkflowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkflowsTable,
    WorkflowRow,
    $$WorkflowsTableFilterComposer,
    $$WorkflowsTableOrderingComposer,
    $$WorkflowsTableAnnotationComposer,
    $$WorkflowsTableCreateCompanionBuilder,
    $$WorkflowsTableUpdateCompanionBuilder,
    (WorkflowRow, BaseReferences<_$AppDatabase, $WorkflowsTable, WorkflowRow>),
    WorkflowRow,
    PrefetchHooks Function()> {
  $$WorkflowsTableTableManager(_$AppDatabase db, $WorkflowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkflowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkflowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkflowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> triggerRule = const Value.absent(),
            Value<String> steps = const Value.absent(),
            Value<String> requiredConfirmations = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              WorkflowsCompanion(
            id: id,
            name: name,
            description: description,
            triggerRule: triggerRule,
            steps: steps,
            requiredConfirmations: requiredConfirmations,
            enabled: enabled,
            createdBy: createdBy,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> description = const Value.absent(),
            Value<String> triggerRule = const Value.absent(),
            required String steps,
            Value<String> requiredConfirmations = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<String> createdBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              WorkflowsCompanion.insert(
            id: id,
            name: name,
            description: description,
            triggerRule: triggerRule,
            steps: steps,
            requiredConfirmations: requiredConfirmations,
            enabled: enabled,
            createdBy: createdBy,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WorkflowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkflowsTable,
    WorkflowRow,
    $$WorkflowsTableFilterComposer,
    $$WorkflowsTableOrderingComposer,
    $$WorkflowsTableAnnotationComposer,
    $$WorkflowsTableCreateCompanionBuilder,
    $$WorkflowsTableUpdateCompanionBuilder,
    (WorkflowRow, BaseReferences<_$AppDatabase, $WorkflowsTable, WorkflowRow>),
    WorkflowRow,
    PrefetchHooks Function()>;
typedef $$ModelCallLogsTableCreateCompanionBuilder = ModelCallLogsCompanion
    Function({
  Value<int> id,
  Value<int> agentId,
  Value<int> channelId,
  Value<int> modelId,
  Value<String> request,
  Value<String> response,
  Value<String> status,
  Value<String> error,
  Value<DateTime> createdAt,
});
typedef $$ModelCallLogsTableUpdateCompanionBuilder = ModelCallLogsCompanion
    Function({
  Value<int> id,
  Value<int> agentId,
  Value<int> channelId,
  Value<int> modelId,
  Value<String> request,
  Value<String> response,
  Value<String> status,
  Value<String> error,
  Value<DateTime> createdAt,
});

class $$ModelCallLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelCallLogsTable> {
  $$ModelCallLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get modelId => $composableBuilder(
      column: $table.modelId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get request => $composableBuilder(
      column: $table.request, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get response => $composableBuilder(
      column: $table.response, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ModelCallLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelCallLogsTable> {
  $$ModelCallLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get modelId => $composableBuilder(
      column: $table.modelId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get request => $composableBuilder(
      column: $table.request, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get response => $composableBuilder(
      column: $table.response, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ModelCallLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelCallLogsTable> {
  $$ModelCallLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get agentId =>
      $composableBuilder(column: $table.agentId, builder: (column) => column);

  GeneratedColumn<int> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<int> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get request =>
      $composableBuilder(column: $table.request, builder: (column) => column);

  GeneratedColumn<String> get response =>
      $composableBuilder(column: $table.response, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ModelCallLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ModelCallLogsTable,
    ModelCallLogRow,
    $$ModelCallLogsTableFilterComposer,
    $$ModelCallLogsTableOrderingComposer,
    $$ModelCallLogsTableAnnotationComposer,
    $$ModelCallLogsTableCreateCompanionBuilder,
    $$ModelCallLogsTableUpdateCompanionBuilder,
    (
      ModelCallLogRow,
      BaseReferences<_$AppDatabase, $ModelCallLogsTable, ModelCallLogRow>
    ),
    ModelCallLogRow,
    PrefetchHooks Function()> {
  $$ModelCallLogsTableTableManager(_$AppDatabase db, $ModelCallLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelCallLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelCallLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelCallLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<int> channelId = const Value.absent(),
            Value<int> modelId = const Value.absent(),
            Value<String> request = const Value.absent(),
            Value<String> response = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> error = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ModelCallLogsCompanion(
            id: id,
            agentId: agentId,
            channelId: channelId,
            modelId: modelId,
            request: request,
            response: response,
            status: status,
            error: error,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<int> channelId = const Value.absent(),
            Value<int> modelId = const Value.absent(),
            Value<String> request = const Value.absent(),
            Value<String> response = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> error = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ModelCallLogsCompanion.insert(
            id: id,
            agentId: agentId,
            channelId: channelId,
            modelId: modelId,
            request: request,
            response: response,
            status: status,
            error: error,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ModelCallLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ModelCallLogsTable,
    ModelCallLogRow,
    $$ModelCallLogsTableFilterComposer,
    $$ModelCallLogsTableOrderingComposer,
    $$ModelCallLogsTableAnnotationComposer,
    $$ModelCallLogsTableCreateCompanionBuilder,
    $$ModelCallLogsTableUpdateCompanionBuilder,
    (
      ModelCallLogRow,
      BaseReferences<_$AppDatabase, $ModelCallLogsTable, ModelCallLogRow>
    ),
    ModelCallLogRow,
    PrefetchHooks Function()>;
typedef $$ExecutionLogsTableCreateCompanionBuilder = ExecutionLogsCompanion
    Function({
  Value<int> id,
  Value<int> skillId,
  Value<int> agentId,
  Value<int> workflowId,
  Value<String> capability,
  Value<String> params,
  Value<String> status,
  Value<String> output,
  Value<String> error,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$ExecutionLogsTableUpdateCompanionBuilder = ExecutionLogsCompanion
    Function({
  Value<int> id,
  Value<int> skillId,
  Value<int> agentId,
  Value<int> workflowId,
  Value<String> capability,
  Value<String> params,
  Value<String> status,
  Value<String> output,
  Value<String> error,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$ExecutionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ExecutionLogsTable> {
  $$ExecutionLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get skillId => $composableBuilder(
      column: $table.skillId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get workflowId => $composableBuilder(
      column: $table.workflowId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get capability => $composableBuilder(
      column: $table.capability, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get params => $composableBuilder(
      column: $table.params, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get output => $composableBuilder(
      column: $table.output, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ExecutionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExecutionLogsTable> {
  $$ExecutionLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get skillId => $composableBuilder(
      column: $table.skillId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get agentId => $composableBuilder(
      column: $table.agentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get workflowId => $composableBuilder(
      column: $table.workflowId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capability => $composableBuilder(
      column: $table.capability, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get params => $composableBuilder(
      column: $table.params, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get output => $composableBuilder(
      column: $table.output, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ExecutionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExecutionLogsTable> {
  $$ExecutionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<int> get agentId =>
      $composableBuilder(column: $table.agentId, builder: (column) => column);

  GeneratedColumn<int> get workflowId => $composableBuilder(
      column: $table.workflowId, builder: (column) => column);

  GeneratedColumn<String> get capability => $composableBuilder(
      column: $table.capability, builder: (column) => column);

  GeneratedColumn<String> get params =>
      $composableBuilder(column: $table.params, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get output =>
      $composableBuilder(column: $table.output, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExecutionLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExecutionLogsTable,
    ExecutionLogRow,
    $$ExecutionLogsTableFilterComposer,
    $$ExecutionLogsTableOrderingComposer,
    $$ExecutionLogsTableAnnotationComposer,
    $$ExecutionLogsTableCreateCompanionBuilder,
    $$ExecutionLogsTableUpdateCompanionBuilder,
    (
      ExecutionLogRow,
      BaseReferences<_$AppDatabase, $ExecutionLogsTable, ExecutionLogRow>
    ),
    ExecutionLogRow,
    PrefetchHooks Function()> {
  $$ExecutionLogsTableTableManager(_$AppDatabase db, $ExecutionLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExecutionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExecutionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExecutionLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> skillId = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<int> workflowId = const Value.absent(),
            Value<String> capability = const Value.absent(),
            Value<String> params = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> output = const Value.absent(),
            Value<String> error = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ExecutionLogsCompanion(
            id: id,
            skillId: skillId,
            agentId: agentId,
            workflowId: workflowId,
            capability: capability,
            params: params,
            status: status,
            output: output,
            error: error,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> skillId = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<int> workflowId = const Value.absent(),
            Value<String> capability = const Value.absent(),
            Value<String> params = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> output = const Value.absent(),
            Value<String> error = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ExecutionLogsCompanion.insert(
            id: id,
            skillId: skillId,
            agentId: agentId,
            workflowId: workflowId,
            capability: capability,
            params: params,
            status: status,
            output: output,
            error: error,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExecutionLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExecutionLogsTable,
    ExecutionLogRow,
    $$ExecutionLogsTableFilterComposer,
    $$ExecutionLogsTableOrderingComposer,
    $$ExecutionLogsTableAnnotationComposer,
    $$ExecutionLogsTableCreateCompanionBuilder,
    $$ExecutionLogsTableUpdateCompanionBuilder,
    (
      ExecutionLogRow,
      BaseReferences<_$AppDatabase, $ExecutionLogsTable, ExecutionLogRow>
    ),
    ExecutionLogRow,
    PrefetchHooks Function()>;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required int agentId,
  Value<String> title,
  Value<String> messagesJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<int> agentId,
  Value<String> title,
  Value<String> messagesJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, SessionRow> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AgentsTable _agentIdTable(_$AppDatabase db) => db.agents
      .createAlias($_aliasNameGenerator(db.sessions.agentId, db.agents.id));

  $$AgentsTableProcessedTableManager get agentId {
    final $_column = $_itemColumn<int>('agent_id')!;

    final manager = $$AgentsTableTableManager($_db, $_db.agents)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_agentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messagesJson => $composableBuilder(
      column: $table.messagesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AgentsTableFilterComposer get agentId {
    final $$AgentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableFilterComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messagesJson => $composableBuilder(
      column: $table.messagesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AgentsTableOrderingComposer get agentId {
    final $$AgentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableOrderingComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get messagesJson => $composableBuilder(
      column: $table.messagesJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AgentsTableAnnotationComposer get agentId {
    final $$AgentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.agentId,
        referencedTable: $db.agents,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AgentsTableAnnotationComposer(
              $db: $db,
              $table: $db.agents,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionsTable,
    SessionRow,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (SessionRow, $$SessionsTableReferences),
    SessionRow,
    PrefetchHooks Function({bool agentId})> {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> agentId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> messagesJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SessionsCompanion(
            id: id,
            agentId: agentId,
            title: title,
            messagesJson: messagesJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int agentId,
            Value<String> title = const Value.absent(),
            Value<String> messagesJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SessionsCompanion.insert(
            id: id,
            agentId: agentId,
            title: title,
            messagesJson: messagesJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SessionsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({agentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (agentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.agentId,
                    referencedTable:
                        $$SessionsTableReferences._agentIdTable(db),
                    referencedColumn:
                        $$SessionsTableReferences._agentIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionsTable,
    SessionRow,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (SessionRow, $$SessionsTableReferences),
    SessionRow,
    PrefetchHooks Function({bool agentId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AgentsTableTableManager get agents =>
      $$AgentsTableTableManager(_db, _db.agents);
  $$ModelChannelsTableTableManager get modelChannels =>
      $$ModelChannelsTableTableManager(_db, _db.modelChannels);
  $$ModelCatalogTableTableManager get modelCatalog =>
      $$ModelCatalogTableTableManager(_db, _db.modelCatalog);
  $$MemoryEntriesTableTableManager get memoryEntries =>
      $$MemoryEntriesTableTableManager(_db, _db.memoryEntries);
  $$SkillsTableTableManager get skills =>
      $$SkillsTableTableManager(_db, _db.skills);
  $$SkillUsageTableTableManager get skillUsage =>
      $$SkillUsageTableTableManager(_db, _db.skillUsage);
  $$SkillVersionsTableTableManager get skillVersions =>
      $$SkillVersionsTableTableManager(_db, _db.skillVersions);
  $$WorkflowsTableTableManager get workflows =>
      $$WorkflowsTableTableManager(_db, _db.workflows);
  $$ModelCallLogsTableTableManager get modelCallLogs =>
      $$ModelCallLogsTableTableManager(_db, _db.modelCallLogs);
  $$ExecutionLogsTableTableManager get executionLogs =>
      $$ExecutionLogsTableTableManager(_db, _db.executionLogs);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
}
