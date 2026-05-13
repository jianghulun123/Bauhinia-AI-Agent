import 'dart:convert';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../repositories/skill_repository.dart';
import 'permission_controller.dart';

class SkillCallResult {
  final bool success;
  final String output;
  final String error;
  final bool needConfirm;
  final String riskLevel;
  final String action;
  final String capability;
  final Map<String, dynamic> params;
  final int executionLogId;

  const SkillCallResult({
    this.success = false,
    this.output = '',
    this.error = '',
    this.needConfirm = false,
    this.riskLevel = 'low',
    this.action = '',
    this.capability = '',
    this.params = const {},
    this.executionLogId = 0,
  });
}

class SkillCandidate {
  final String name;
  final String description;
  final String purpose;
  final String type;
  final String riskLevel;
  final Map<String, dynamic> parameters;
  final List<ExecStep> executionSteps;

  const SkillCandidate({
    required this.name,
    required this.description,
    required this.purpose,
    required this.type,
    this.riskLevel = 'low',
    this.parameters = const {},
    this.executionSteps = const [],
  });
}

class ExecStep {
  final String type;
  final String command;
  final String content;
  final Map<String, dynamic> params;

  const ExecStep({
    this.type = '',
    this.command = '',
    this.content = '',
    this.params = const {},
  });

  factory ExecStep.fromJson(Map<String, dynamic> json) => ExecStep(
        type: json['type'] as String? ?? '',
        command: json['command'] as String? ?? '',
        content: json['content'] as String? ?? '',
        params: (json['params'] as Map<String, dynamic>?) ?? const {},
      );

  Map<String, dynamic> toJson() => {
        if (type.isNotEmpty) 'type': type,
        if (command.isNotEmpty) 'command': command,
        if (content.isNotEmpty) 'content': content,
        if (params.isNotEmpty) 'params': params,
      };
}

abstract class SkillExecutor {
  Future<String> execute(SkillRow skill, Map<String, dynamic> params);
}

class PromptSkillExecutor implements SkillExecutor {
  @override
  Future<String> execute(SkillRow skill, Map<String, dynamic> params) async {
    final List<dynamic> steps;
    try {
      steps = jsonDecode(skill.executionSteps) as List<dynamic>;
    } catch (e) {
      return '';
    }

    final buf = StringBuffer();
    for (final step in steps) {
      if (step is! Map<String, dynamic>) continue;
      final type = step['type'] as String? ?? '';
      if (type == 'prompt') {
        var content = step['content'] as String? ?? '';
        for (final entry in params.entries) {
          content = content.replaceAll('{{${entry.key}}}', '${entry.value}');
        }
        buf.write(content);
      } else {
        buf.write('[${steps.indexOf(step) + 1}: type=$type]');
      }
    }
    return buf.toString();
  }
}

class LocalActionSkillExecutor implements SkillExecutor {
  @override
  Future<String> execute(SkillRow skill, Map<String, dynamic> params) async {
    final List<dynamic> steps;
    try {
      steps = jsonDecode(skill.executionSteps) as List<dynamic>;
    } catch (e) {
      return 'local_action skill ${skill.name} executed';
    }

    for (final step in steps) {
      if (step is! Map<String, dynamic>) continue;
      final type = step['type'] as String? ?? '';
      if (type == 'prompt' || type == 'action') {
        return 'local_action executed: ${step['content']} (params: $params)';
      }
    }
    return 'local_action skill ${skill.name} executed';
  }
}

class ShizukuSkillExecutor implements SkillExecutor {
  static const _allowedCommands = {
    'package.list',
    'package.info',
    'device.info',
    'battery.info',
    'network.info',
    'storage.info',
    'settings.get',
    'settings.put',
    'shell.exec',
    'clipboard.read',
    'clipboard.write',
    'notification.list',
    'screenshot.capture',
    'app.force_stop',
    'app.clear_data',
    'app.uninstall',
    'wifi.toggle',
    'bluetooth.toggle',
    'input.tap',
    'input.swipe',
    'input.text',
    'input.keyevent',
  };

  @override
  Future<String> execute(SkillRow skill, Map<String, dynamic> params) async {
    var command = (params['command'] as String?) ?? '';

    if (command.isEmpty) {
      try {
        final steps = jsonDecode(skill.executionSteps) as List<dynamic>;
        for (final step in steps) {
          if (step is! Map<String, dynamic>) continue;
          if (step['type'] == 'shizuku' && step['command'] != null) {
            command = step['command'] as String;
            break;
          }
        }
      } catch (_) {}
    }

    if (command.isEmpty) command = 'package.list';
    if (!_allowedCommands.contains(command)) {
      throw Exception('unsupported shizuku capability: $command');
    }

    final mergedParams = <String, dynamic>{};
    try {
      final steps = jsonDecode(skill.executionSteps) as List<dynamic>;
      for (final step in steps) {
        if (step is! Map<String, dynamic>) continue;
        if (step['type'] == 'shizuku') {
          final stepParams = step['params'] as Map<String, dynamic>? ?? {};
          mergedParams.addAll(stepParams);
        }
      }
    } catch (_) {}
    mergedParams.addAll(params);

    final payload = {
      'action': 'android_bridge_required',
      'capability': command,
      'params': mergedParams,
      'requires_confirm': true,
      'requires_android': true,
      'execution_strategy': 'flutter_native_bridge',
    };
    return jsonEncode(payload);
  }
}

SkillExecutor _executorFor(String type) {
  switch (type) {
    case 'local_action':
      return LocalActionSkillExecutor();
    case 'shizuku':
      return ShizukuSkillExecutor();
    case 'prompt':
    default:
      return PromptSkillExecutor();
  }
}

AndroidBridgePayload? _parseAndroidBridge(String output) {
  if (output.isEmpty) return null;
  try {
    final map = jsonDecode(output) as Map<String, dynamic>;
    final action = map['action'] as String? ?? '';
    final capability = map['capability'] as String? ?? '';
    if (action == 'android_bridge_required' &&
        capability.isNotEmpty) {
      return AndroidBridgePayload(
        action: action,
        capability: capability,
        params: (map['params'] as Map<String, dynamic>?) ?? const {},
      );
    }
  } catch (_) {}
  return null;
}

class AndroidBridgePayload {
  final String action;
  final String capability;
  final Map<String, dynamic> params;
  const AndroidBridgePayload({
    required this.action,
    required this.capability,
    this.params = const {},
  });
}

class SkillService {
  final AppDatabase _db;
  final SkillRepository _skillRepo;
  final PermissionController _permission;

  SkillService(this._db, this._skillRepo)
      : _permission = PermissionController(_skillRepo);

  Future<List<SkillRow>> listSkills() => _skillRepo.list();

  Future<SkillRow?> getSkill(int id) => _skillRepo.get(id);

  Future<List<SkillUsageRow>> getUsageTable({int? agentId}) =>
      _skillRepo.getUsageTable(agentId: agentId);

  Future<SkillCallResult> call(
    int skillId, {
    Map<String, dynamic> params = const {},
    int agentId = 0,
    bool confirmed = false,
    String reason = '',
  }) async {
    final skill = await _skillRepo.get(skillId);
    if (skill == null) {
      return const SkillCallResult(
          success: false, error: 'skill not found');
    }
    if (!skill.enabled) {
      return const SkillCallResult(
          success: false, error: 'skill is disabled');
    }

    final check = await _permission.checkSkill(skillId);
    if (!check.allowed) {
      return SkillCallResult(
          success: false, error: check.reason, riskLevel: skill.riskLevel);
    }
    if (check.needConfirm && !confirmed) {
      return SkillCallResult(
        needConfirm: true,
        riskLevel: skill.riskLevel,
        error: 'confirmation required',
      );
    }

    final executor = _executorFor(skill.type);
    String output;
    String status;
    String? errorMsg;
    try {
      output = await executor.execute(skill, params);
      status = 'success';
    } catch (e) {
      output = '';
      status = 'error';
      errorMsg = e.toString();
    }

    final bridge = _parseAndroidBridge(output);
    if (bridge != null) status = 'pending_android_bridge';

    final now = DateTime.now();

    final logId = await _db.into(_db.executionLogs).insert(
          ExecutionLogsCompanion(
            skillId: Value(skillId),
            agentId: Value(agentId),
            capability: Value(bridge?.capability ?? ''),
            params: Value(jsonEncode(params)),
            status: Value(status),
            output: Value(output),
            error: Value(errorMsg ?? ''),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    if (errorMsg != null) {
      return SkillCallResult(
        success: false,
        error: errorMsg,
        riskLevel: skill.riskLevel,
        executionLogId: logId,
      );
    }

    if (bridge != null) {
      return SkillCallResult(
        success: true,
        output: output,
        riskLevel: skill.riskLevel,
        action: bridge.action,
        capability: bridge.capability,
        params: bridge.params,
        executionLogId: logId,
      );
    }

    return SkillCallResult(
      success: true,
      output: output,
      riskLevel: skill.riskLevel,
      executionLogId: logId,
    );
  }

  Future<SkillRow> createCandidate(SkillCandidate candidate) async {
    final paramsSchema = jsonEncode(candidate.parameters);
    final stepsJson = jsonEncode(
        candidate.executionSteps.map((s) => s.toJson()).toList());

    final id = await _skillRepo.createCandidate(
      name: candidate.name,
      description: candidate.description,
      purpose: candidate.purpose,
      type: candidate.type,
      riskLevel: candidate.riskLevel,
      parametersSchema: paramsSchema,
      executionSteps: stepsJson,
      confirmPolicy: 'always',
    );

    final skill = await _skillRepo.get(id);
    if (skill == null) throw StateError('创建 Skill 候选后无法读取');
    return skill;
  }

  Future<void> approveCandidate(int skillId) async {
    await _skillRepo.approveCandidate(skillId);
  }

  Future<void> rejectCandidate(int skillId) async {
    await _skillRepo.rejectCandidate(skillId);
  }

  Future<void> ensureUsageRecord(int skillId) async {
    final skill = await _skillRepo.get(skillId);
    if (skill == null) return;

    await _skillRepo.ensureUsageRecord(
      skillId,
      name: skill.name,
      purpose: '${skill.description} - ${skill.type}',
      type: skill.type,
      riskLevel: skill.riskLevel,
      enabled: skill.enabled,
    );
  }

  Future<void> updateExecutionLog(
    int logId, {
    required bool success,
    required String output,
    String error = '',
  }) async {
    final now = DateTime.now();
    await (_db.update(_db.executionLogs)
          ..where((t) => t.id.equals(logId)))
        .write(ExecutionLogsCompanion(
      status: Value(success ? 'success' : 'error'),
      output: Value(output),
      error: Value(error),
      updatedAt: Value(now),
    ));
  }
}
