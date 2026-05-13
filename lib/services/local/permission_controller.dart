import 'dart:convert';

import '../../repositories/skill_repository.dart';

class CheckResult {
  final bool allowed;
  final bool needConfirm;
  final String reason;

  const CheckResult({
    required this.allowed,
    this.needConfirm = false,
    this.reason = '',
  });
}

class PermissionController {
  final SkillRepository _skillRepo;

  const PermissionController(this._skillRepo);

  Future<CheckResult> checkSkill(int skillId, {int agentId = 0}) async {
    final skill = await _skillRepo.get(skillId);
    if (skill == null) {
      return const CheckResult(allowed: false, reason: 'skill not found');
    }
    if (!skill.enabled) {
      return const CheckResult(allowed: false, reason: 'skill is disabled');
    }

    final usage = await _skillRepo.getUsageBySkillId(skillId);
    if (usage == null) {
      return const CheckResult(
          allowed: false, reason: 'skill usage not found');
    }
    if (!usage.enabled) {
      return const CheckResult(
          allowed: false, reason: 'skill usage is disabled');
    }
    if (!_isAgentInScope(usage.agentScope, agentId)) {
      return const CheckResult(
          allowed: false, reason: 'agent not in skill scope');
    }

    switch (skill.riskLevel) {
      case 'critical':
        return const CheckResult(
            allowed: false, reason: 'critical operations are blocked');
      case 'high':
        return const CheckResult(
            allowed: true, needConfirm: true, reason: 'high risk requires confirmation');
      case 'medium':
        if (skill.confirmPolicy == 'always') {
          return const CheckResult(
              allowed: true,
              needConfirm: true,
              reason: 'confirmation required by policy');
        }
        return const CheckResult(allowed: true, reason: 'allowed');
      default: // low
        return const CheckResult(allowed: true, reason: 'low risk, auto-approved');
    }
  }

  static bool _isAgentInScope(String scope, int agentId) {
    if (scope.isEmpty || scope == 'all' || scope == '*') return true;
    try {
      final list = jsonDecode(scope) as List<dynamic>;
      return list.any(
          (id) => id == agentId || id.toString() == agentId.toString());
    } catch (_) {
      return false;
    }
  }
}
