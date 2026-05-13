import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

class SkillRepository {
  final AppDatabase _db;

  const SkillRepository(this._db);

  Future<List<SkillRow>> list() {
    return (_db.select(_db.skills)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<SkillRow?> get(int id) {
    return (_db.select(_db.skills)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> create(SkillsCompanion skill) {
    return _db.into(_db.skills).insert(skill);
  }

  Future<int> updateSkill(int id, SkillsCompanion skill) {
    return (_db.update(_db.skills)..where((t) => t.id.equals(id))).write(skill);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.skills)..where((t) => t.id.equals(id))).go();
  }

  Future<List<SkillUsageRow>> getUsageTable({int? agentId}) async {
    final rows = await (_db.select(_db.skillUsage)
          ..where((t) => t.enabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();

    if (agentId == null) return rows;

    return rows.where((u) => _isAgentInScope(u.agentScope, agentId)).toList();
  }

  static bool _isAgentInScope(String scope, int agentId) {
    if (scope.isEmpty || scope == 'all' || scope == '*') return true;
    try {
      final list = jsonDecode(scope) as List<dynamic>;
      return list.any((id) => id == agentId || id.toString() == agentId.toString());
    } catch (_) {
      return false;
    }
  }

  Future<SkillUsageRow?> getUsageBySkillId(int skillId) {
    return (_db.select(_db.skillUsage)
          ..where((t) => t.skillId.equals(skillId)))
        .getSingleOrNull();
  }

  Future<int> createCandidate({
    required String name,
    required String description,
    required String purpose,
    required String type,
    required String riskLevel,
    String parametersSchema = '{}',
    String executionSteps = '[]',
    String permissionScope = '',
    String confirmPolicy = 'always',
    String createdBy = 'agent',
    String agentScope = 'all',
    List<String>? tags,
  }) async {
    final skillId = await _db.transaction(() async {
      final id = await _db.into(_db.skills).insert(
            SkillsCompanion(
              name: Value(name),
              description: Value(description),
              type: Value(type),
              currentVersion: const Value(1),
              parametersSchema: Value(parametersSchema),
              executionSteps: Value(executionSteps),
              permissionScope: Value(permissionScope),
              riskLevel: Value(riskLevel),
              confirmPolicy: Value(confirmPolicy),
              enabled: const Value(false),
              status: const Value('candidate'),
              createdBy: Value(createdBy),
            ),
          );

      await _db.into(_db.skillUsage).insert(
            SkillUsageCompanion(
              skillId: Value(id),
              name: Value(name),
              purpose: Value(purpose),
              type: Value(type),
              riskLevel: Value(riskLevel),
              enabled: const Value(false),
              tags: Value(tags != null ? jsonEncode(tags) : '[]'),
              agentScope: Value(agentScope),
            ),
          );

      await _db.into(_db.skillVersions).insert(
            SkillVersionsCompanion(
              skillId: Value(id),
              version: const Value(1),
              purpose: Value(purpose),
              parametersSchema: Value(parametersSchema),
              executionSteps: Value(executionSteps),
              permissionScope: Value(permissionScope),
              riskLevel: Value(riskLevel),
              confirmPolicy: Value(confirmPolicy),
              createdBy: Value(createdBy),
            ),
          );

      return id;
    });
    return skillId;
  }

  Future<void> approveCandidate(int skillId) async {
    await _db.transaction(() async {
      final now = DateTime.now();
      await (_db.update(_db.skills)
            ..where((t) => t.id.equals(skillId)))
          .write(SkillsCompanion(
        enabled: const Value(true),
        status: const Value('active'),
        updatedAt: Value(now),
      ));
      await (_db.update(_db.skillUsage)
            ..where((t) => t.skillId.equals(skillId)))
          .write(SkillUsageCompanion(
        enabled: const Value(true),
        updatedAt: Value(now),
      ));
    });
  }

  Future<void> rejectCandidate(int skillId) async {
    await _db.transaction(() async {
      final now = DateTime.now();
      await (_db.update(_db.skills)
            ..where((t) => t.id.equals(skillId)))
          .write(SkillsCompanion(
        status: const Value('archived'),
        updatedAt: Value(now),
      ));
      await (_db.update(_db.skillUsage)
            ..where((t) => t.skillId.equals(skillId)))
          .write(SkillUsageCompanion(
        enabled: const Value(false),
        updatedAt: Value(now),
      ));
    });
  }

  Future<void> ensureUsageRecord(
    int skillId, {
    required String name,
    required String purpose,
    required String type,
    required String riskLevel,
    required bool enabled,
    String tags = '[]',
    String agentScope = 'all',
  }) async {
    final existing = await getUsageBySkillId(skillId);
    if (existing != null) return;

    await _db.into(_db.skillUsage).insert(
          SkillUsageCompanion(
            skillId: Value(skillId),
            name: Value(name),
            purpose: Value(purpose),
            type: Value(type),
            riskLevel: Value(riskLevel),
            enabled: Value(enabled),
            tags: Value(tags),
            agentScope: Value(agentScope),
          ),
        );
  }
}
