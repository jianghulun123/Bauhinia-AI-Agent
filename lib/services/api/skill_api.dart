import '../../models/skill.dart';
import '../../models/skill_usage.dart';
import 'api_client.dart';

class SkillCallResult {
  final bool success;
  final String output;
  final String error;
  final bool needConfirm;
  final String action;
  final String capability;
  final Map<String, dynamic> params;
  final int executionLogId;
  final Map<String, dynamic> raw;

  const SkillCallResult({
    this.success = false,
    this.output = '',
    this.error = '',
    this.needConfirm = false,
    this.action = '',
    this.capability = '',
    this.params = const {},
    this.executionLogId = 0,
    this.raw = const {},
  });

  factory SkillCallResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return SkillCallResult(
      success: data['success'] as bool? ?? false,
      output: data['output'] as String? ?? '',
      error: data['error'] as String? ?? '',
      needConfirm: data['need_confirm'] as bool? ?? false,
      action: data['action'] as String? ?? json['action'] as String? ?? '',
      capability: data['capability'] as String? ?? '',
      params: data['params'] as Map<String, dynamic>? ?? const {},
      executionLogId: data['execution_log_id'] as int? ?? 0,
      raw: json,
    );
  }
}

class SkillApi {
  final ApiClient _client;

  SkillApi(this._client);

  Future<List<Skill>> list() async {
    final resp = await _client.get('/api/skills');
    final list = resp['data'] as List<dynamic>;
    return list.map((e) => Skill.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Skill> get(int id) async {
    final resp = await _client.get('/api/skills/$id');
    return Skill.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<Skill> create(Skill skill) async {
    final resp = await _client.post('/api/skills', body: skill.toJson());
    return Skill.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<List<SkillUsage>> getUsageTable({int? agentId}) async {
    final query = <String, String>{
      if (agentId != null) 'agent_id': agentId.toString(),
    };
    final resp = await _client.get('/api/skill-usage-table', query: query);
    final list = resp['data'] as List<dynamic>;
    return list
        .map((e) => SkillUsage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Skill> createCandidate({
    required String name,
    required String description,
    required String purpose,
    required String type,
    required String executionSteps,
    String riskLevel = 'low',
    int agentId = 0,
  }) async {
    final resp = await _client.post(
      '/api/skill-candidates',
      body: {
        'name': name,
        'description': description,
        'purpose': purpose,
        'type': type,
        'execution_steps': executionSteps,
        'risk_level': riskLevel,
        'agent_id': agentId,
      },
    );
    return Skill.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<SkillCallResult> call(
    int skillId, {
    Map<String, dynamic>? params,
    int? agentId,
    bool confirmed = false,
  }) async {
    final query = <String, String>{
      if (agentId != null) 'agent_id': agentId.toString(),
    };
    final resp = await _client.post(
      '/api/skills/$skillId/call',
      body: {
        'params': params ?? {},
        'confirmed': confirmed,
        if (agentId != null) 'agent_id': agentId,
      },
      query: query,
    );
    return SkillCallResult.fromJson(resp as Map<String, dynamic>);
  }

  Future<Skill> approve(int id) async {
    final resp = await _client.post('/api/skills/$id/approve');
    return Skill.fromJson(resp['data'] as Map<String, dynamic>);
  }

  Future<void> reject(int id) async {
    await _client.post('/api/skills/$id/reject');
  }

  Future<void> ensureUsage(int id) async {
    await _client.post('/api/skills/$id/ensure-usage');
  }
}
