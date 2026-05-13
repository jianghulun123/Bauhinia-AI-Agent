import '../../models/workflow.dart';
import 'api_client.dart';

class WorkflowRunResult {
  final bool success;
  final String output;
  final String error;
  final List<dynamic> steps;
  final int abortStep;
  final Map<String, dynamic> raw;

  const WorkflowRunResult({
    this.success = false,
    this.output = '',
    this.error = '',
    this.steps = const [],
    this.abortStep = -1,
    this.raw = const {},
  });

  factory WorkflowRunResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return WorkflowRunResult(
      success: data['success'] as bool? ?? false,
      output: data['output'] as String? ?? '',
      error: data['error'] as String? ?? '',
      steps: data['steps'] as List<dynamic>? ?? [],
      abortStep: data['abort_step'] as int? ?? -1,
      raw: json,
    );
  }
}

class WorkflowApi {
  final ApiClient _client;

  WorkflowApi(this._client);

  Future<List<Workflow>> list() async {
    final resp = await _client.get('/api/workflows');
    final list = resp['data'] as List<dynamic>;
    return list
        .map((e) => Workflow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Workflow> get(int id) async {
    final resp = await _client.get('/api/workflows/$id');
    return Workflow.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Workflow> create(Workflow workflow) async {
    final resp = await _client.post('/api/workflows', body: workflow.toJson());
    return Workflow.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Workflow> update(int id, Workflow workflow) async {
    final resp = await _client.put(
      '/api/workflows/$id',
      body: workflow.toJson(),
    );
    return Workflow.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/workflows/$id');
  }

  Future<WorkflowRunResult> run(
    int workflowId, {
    Map<String, dynamic>? params,
    int? agentId,
  }) async {
    final resp = await _client.post(
      '/api/workflows/$workflowId/run',
      body: {'params': params ?? {}, if (agentId != null) 'agent_id': agentId},
    );
    return WorkflowRunResult.fromJson(resp as Map<String, dynamic>);
  }

  Future<WorkflowRunResult> resume(
    int workflowId, {
    required int fromStep,
    Map<String, dynamic>? params,
    int? agentId,
  }) async {
    final resp = await _client.post(
      '/api/workflows/$workflowId/resume',
      body: {
        'from_step': fromStep,
        'params': params ?? {},
        if (agentId != null) 'agent_id': agentId,
      },
    );
    return WorkflowRunResult.fromJson(resp as Map<String, dynamic>);
  }
}
