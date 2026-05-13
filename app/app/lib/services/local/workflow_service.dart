import 'dart:convert';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../repositories/workflow_repository.dart';
import 'skill_service.dart';

class WorkflowLogEntry {
  final int stepIndex;
  final String stepType;
  final String status;
  final String output;
  final String error;

  const WorkflowLogEntry({
    required this.stepIndex,
    required this.stepType,
    this.status = '',
    this.output = '',
    this.error = '',
  });

  Map<String, dynamic> toJson() => {
        'step_index': stepIndex,
        'step_type': stepType,
        'status': status,
        'output': output,
        'error': error,
      };
}

class WorkflowRunResult {
  final bool success;
  final String output;
  final List<WorkflowLogEntry> steps;
  final String error;
  final int abortStep;

  const WorkflowRunResult({
    this.success = false,
    this.output = '',
    this.steps = const [],
    this.error = '',
    this.abortStep = -1,
  });
}

class WfStep {
  final String id;
  final String type;
  final int skillId;
  final String content;
  final Map<String, dynamic> params;

  const WfStep({
    this.id = '',
    this.type = '',
    this.skillId = 0,
    this.content = '',
    this.params = const {},
  });

  factory WfStep.fromJson(Map<String, dynamic> json) {
    var skillId = 0;
    final rawSkillId = json['skill_id'];
    if (rawSkillId != null) {
      skillId = _parseInt(rawSkillId);
    }
    return WfStep(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      skillId: skillId,
      content: json['content'] as String? ?? '',
      params: (json['params'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

Map<String, dynamic> _mergeParams(
  Map<String, dynamic> stepParams,
  Map<String, dynamic> globalParams,
) {
  final merged = Map<String, dynamic>.from(globalParams);
  merged.addAll(stepParams);
  return merged;
}

String _replaceVars(String content, Map<String, dynamic> params) {
  var result = content;
  for (final entry in params.entries) {
    result = result.replaceAll('{{${entry.key}}}', '${entry.value}');
  }
  return result;
}

String _buildOutput(List<WorkflowLogEntry> logs) {
  final buf = StringBuffer();
  for (final log in logs) {
    if (log.status == 'success' && log.output.isNotEmpty) {
      buf.writeln(log.output);
    }
  }
  return buf.toString();
}

class WorkflowService {
  final WorkflowRepository _repo;
  final SkillService _skillService;

  WorkflowService(this._repo, this._skillService);

  Future<List<WorkflowRow>> list() => _repo.list();

  Future<WorkflowRow?> get(int id) => _repo.get(id);

  Future<int> create({
    required String name,
    String description = '',
    String triggerRule = '',
    String steps = '[]',
    String requiredConfirmations = '',
    bool enabled = true,
    String createdBy = 'user',
  }) async {
    return _repo.create(WorkflowsCompanion(
      name: Value(name),
      description: Value(description),
      triggerRule: Value(triggerRule),
      steps: Value(steps),
      requiredConfirmations: Value(requiredConfirmations),
      enabled: Value(enabled),
      createdBy: Value(createdBy),
    ));
  }

  Future<void> update(
    int id, {
    String? name,
    String? description,
    String? triggerRule,
    String? steps,
    String? requiredConfirmations,
    bool? enabled,
  }) async {
    final companion = WorkflowsCompanion(
      name: name != null ? Value(name) : const Value.absent(),
      description: description != null ? Value(description) : const Value.absent(),
      triggerRule: triggerRule != null ? Value(triggerRule) : const Value.absent(),
      steps: steps != null ? Value(steps) : const Value.absent(),
      requiredConfirmations: requiredConfirmations != null
          ? Value(requiredConfirmations)
          : const Value.absent(),
      enabled: enabled != null ? Value(enabled) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    await _repo.updateWorkflow(id, companion);
  }

  Future<void> delete(int id) => _repo.delete(id);

  Future<WorkflowRunResult> run(
    int workflowId, {
    Map<String, dynamic> params = const {},
    int agentId = 0,
  }) async {
    final wf = await _repo.get(workflowId);
    if (wf == null) {
      return const WorkflowRunResult(success: false, error: 'workflow not found');
    }
    if (!wf.enabled) {
      return const WorkflowRunResult(success: false, error: 'workflow is disabled');
    }

    List<WfStep> steps;
    try {
      final list = jsonDecode(wf.steps) as List<dynamic>;
      steps = list
          .map((e) => WfStep.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return WorkflowRunResult(success: false, error: 'parse steps: $e');
    }

    final Set<int> confirmSet = {};
    if (wf.requiredConfirmations.isNotEmpty) {
      try {
        final list = jsonDecode(wf.requiredConfirmations) as List<dynamic>;
        for (final c in list) {
          confirmSet.add(_parseInt(c));
        }
      } catch (_) {}
    }

    return _runSteps(steps, params, agentId, confirmSet);
  }

  Future<WorkflowRunResult> resume(
    int workflowId, {
    Map<String, dynamic> params = const {},
    int agentId = 0,
    required int fromStep,
  }) async {
    final wf = await _repo.get(workflowId);
    if (wf == null) {
      return const WorkflowRunResult(success: false, error: 'workflow not found');
    }
    if (!wf.enabled) {
      return const WorkflowRunResult(success: false, error: 'workflow is disabled');
    }

    List<WfStep> steps;
    try {
      final list = jsonDecode(wf.steps) as List<dynamic>;
      steps = list
          .map((e) => WfStep.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return const WorkflowRunResult(success: false, error: 'invalid steps');
    }

    if (fromStep + 1 >= steps.length) {
      return const WorkflowRunResult(success: true, output: 'no more steps');
    }

    return _runSteps(steps.sublist(fromStep + 1), params, agentId, {});
  }

  Future<WorkflowRunResult> _runSteps(
    List<WfStep> steps,
    Map<String, dynamic> params,
    int agentId,
    Set<int> confirmSet,
  ) async {
    final logs = <WorkflowLogEntry>[];

    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];

      if (confirmSet.contains(i)) {
        logs.add(WorkflowLogEntry(
          stepIndex: i,
          stepType: step.type,
          status: 'needs_confirmation',
          output: '等待用户确认: ${step.content}',
        ));
        return WorkflowRunResult(
          success: false,
          output: _buildOutput(logs),
          steps: logs,
          error: 'confirmation required',
          abortStep: i,
        );
      }

      switch (step.type) {
        case 'skill':
          final merged = _mergeParams(step.params, params);
          final result = await _skillService.call(
            step.skillId,
            params: merged,
            agentId: agentId,
          );
          if (result.success) {
            logs.add(WorkflowLogEntry(
              stepIndex: i,
              stepType: step.type,
              status: 'success',
              output: result.output,
            ));
          } else {
            logs.add(WorkflowLogEntry(
              stepIndex: i,
              stepType: step.type,
              status: 'failed',
              error: result.error,
            ));
            return WorkflowRunResult(
              success: false,
              output: _buildOutput(logs),
              steps: logs,
              error: result.error,
              abortStep: i,
            );
          }
          break;

        case 'prompt':
        case 'llm':
          logs.add(WorkflowLogEntry(
            stepIndex: i,
            stepType: step.type,
            status: 'success',
            output: _replaceVars(step.content, params),
          ));
          break;

        case 'confirm':
          logs.add(WorkflowLogEntry(
            stepIndex: i,
            stepType: 'confirm',
            status: 'success',
            output: 'confirmed',
          ));
          break;

        default:
          logs.add(WorkflowLogEntry(
            stepIndex: i,
            stepType: step.type,
            status: 'skipped',
            output: 'unknown step type: ${step.type}',
          ));
      }
    }

    return WorkflowRunResult(
      success: true,
      output: _buildOutput(logs),
      steps: logs,
    );
  }
}
