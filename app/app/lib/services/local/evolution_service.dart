import 'dart:convert';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../repositories/skill_repository.dart';
import '../../repositories/memory_repository.dart';
import 'skill_service.dart';

class EvolutionCandidate {
  final String type;
  final String riskLevel;
  final String content;
  final String source;
  final int agentId;
  final Map<String, dynamic>? data;

  const EvolutionCandidate({
    required this.type,
    this.riskLevel = 'low',
    this.content = '',
    this.source = '',
    this.agentId = 0,
    this.data,
  });
}

class PendingReview {
  final List<SkillRow> skills;
  final List<MemoryEntryRow> memories;

  const PendingReview({this.skills = const [], this.memories = const []});
}

class SkillFrequency {
  final int skillId;
  final int count;
  final String skillName;
  final String skillType;

  const SkillFrequency({
    required this.skillId,
    required this.count,
    this.skillName = '',
    this.skillType = '',
  });
}

class EvolutionService {
  final AppDatabase _db;
  final SkillRepository _skillRepo;
  final MemoryRepository _memoryRepo;

  EvolutionService(this._db, this._skillRepo, this._memoryRepo);

  Future<PendingReview> getPendingReview() async {
    final skills = await (_db.select(_db.skills)
          ..where(
              (t) => t.status.equals('candidate') | t.status.equals('pending_review'))
          ..orderBy([(t) => OrderingTerm.desc(t.id)]))
        .get();

    final memories = await (_db.select(_db.memoryEntries)
          ..where((t) => t.status.equals('candidate'))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();

    return PendingReview(skills: skills, memories: memories);
  }

  Future<List<SkillFrequency>> collect(int agentId) async {
    final recentLogs = await (_db.select(_db.executionLogs)
          ..where((t) =>
              t.agentId.equals(agentId) &
              t.status.equals('success') &
              t.skillId.isBiggerOrEqualValue(1))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(50))
        .get();

    final counts = <int, int>{};
    for (final log in recentLogs) {
      if (log.skillId > 0) {
        counts[log.skillId] = (counts[log.skillId] ?? 0) + 1;
      }
    }

    final result = <SkillFrequency>[];
    for (final entry in counts.entries) {
      if (entry.value >= 3) {
        final skill = await _skillRepo.get(entry.key);
        result.add(SkillFrequency(
          skillId: entry.key,
          count: entry.value,
          skillName: skill?.name ?? '',
          skillType: skill?.type ?? '',
        ));
      }
    }

    result.sort((a, b) => b.count.compareTo(a.count));
    return result;
  }

  Future<SkillRow> generateSkillCandidate({
    required String name,
    required String description,
    required String purpose,
    required String type,
    required String riskLevel,
    Map<String, dynamic> parameters = const {},
    List<ExecStep> executionSteps = const [],
  }) async {
    final paramsSchema = jsonEncode(parameters);
    final stepsJson =
        jsonEncode(executionSteps.map((s) => s.toJson()).toList());

    final id = await _skillRepo.createCandidate(
      name: name,
      description: description,
      purpose: purpose,
      type: type,
      riskLevel: riskLevel,
      parametersSchema: paramsSchema,
      executionSteps: stepsJson,
      confirmPolicy: 'always',
      createdBy: 'agent',
    );

    final skill = await _skillRepo.get(id);
    if (skill == null) throw StateError('生成 Skill 候选后无法读取');
    return skill;
  }

  Future<MemoryEntryRow?> generateMemoryCandidate({
    required int agentId,
    required String title,
    required String content,
    String level = 'L2',
    String type = 'fact',
    int importance = 0,
  }) async {
    final summary = content.length > 200 ? '${content.substring(0, 200)}...' : content;

    final id = await _memoryRepo.create(
      MemoryEntriesCompanion(
        agentId: Value(agentId),
        level: Value(level),
        title: Value(title),
        summary: Value(summary),
        type: Value(type),
        importance: Value(importance),
        status: const Value('candidate'),
        source: const Value('agent'),
      ),
    );

    return _memoryRepo.get(id);
  }

  Future<void> approveSkill(int skillId) async {
    await _skillRepo.approveCandidate(skillId);
  }

  Future<void> rejectSkill(int skillId) async {
    await _skillRepo.rejectCandidate(skillId);
  }

  Future<void> approveMemory(int memoryId) async {
    await _memoryRepo.updateMemory(
      memoryId,
      MemoryEntriesCompanion(
        status: const Value('active'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> rejectMemory(int memoryId) async {
    await _memoryRepo.updateMemory(
      memoryId,
      MemoryEntriesCompanion(
        status: const Value('archived'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
