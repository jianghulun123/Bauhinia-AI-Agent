import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../../models/memory.dart';
import '../../repositories/memory_repository.dart';

class MemoryContext {
  final String level;
  final String title;
  final String summary;

  const MemoryContext({
    required this.level,
    required this.title,
    required this.summary,
  });
}

class MemorySearchResult {
  final MemoryEntry entry;
  final String content;
  final double relevance;

  const MemorySearchResult({
    required this.entry,
    required this.content,
    required this.relevance,
  });
}

class MemoryService {
  final MemoryRepository _repo;

  const MemoryService(this._repo);

  Future<List<MemoryEntry>> list({int? agentId, String? level}) async {
    final rows = await _repo.list(agentId: agentId, level: level);
    return rows.map(_fromRow).toList();
  }

  Future<Map<String, dynamic>?> get(int id) async {
    final row = await _repo.get(id);
    if (row == null) return null;
    return {'entry': _fromRow(row), 'content': row.summary};
  }

  Future<MemoryEntry> create({
    required int agentId,
    required String title,
    required String content,
    String level = 'L2',
    String type = '',
    int importance = 0,
    String tags = '',
    String source = 'user',
  }) async {
    final id = await _repo.create(
      MemoryEntriesCompanion(
        agentId: Value(agentId),
        title: Value(title),
        summary: Value(content),
        level: Value(level),
        type: Value(type),
        importance: Value(importance),
        tags: Value(tags),
        source: Value(source),
        status: const Value('active'),
      ),
    );
    final row = await _repo.get(id);
    return _fromRow(row!);
  }

  Future<void> updateMemory(int id, String content) async {
    await _repo.updateMemory(
      id,
      MemoryEntriesCompanion(
        summary: Value(content),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> delete(int id) async {
    final row = await _repo.get(id);
    if (row == null) return;

    if (row.level == 'L3') {
      await _repo.updateMemory(
        id,
        MemoryEntriesCompanion(
          status: const Value('archived'),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await _repo.delete(id);
    }
  }

  Future<void> cleanL1(int agentId) async {
    await _repo.cleanL1(agentId);
  }

  Future<List<MemorySearchResult>> search(
    int agentId,
    String query, {
    int limit = 5,
  }) async {
    if (query.trim().isEmpty) return [];

    final rows = await _repo.search(agentId, query, limit: limit);

    final results = <MemorySearchResult>[];
    for (final row in rows) {
      final entry = _fromRow(row);
      final relevance = _calcRelevance(row, query);
      results.add(MemorySearchResult(
        entry: entry,
        content: row.summary,
        relevance: relevance,
      ));
    }

    results.sort((a, b) => b.relevance.compareTo(a.relevance));
    return results.take(limit).toList();
  }

  Future<List<MemoryContext>> searchForContext(
    int agentId,
    String query, {
    int limit = 5,
  }) async {
    final results = await search(agentId, query, limit: limit);
    return results
        .map((r) => MemoryContext(
              level: r.entry.level,
              title: r.entry.title,
              summary: r.content,
            ))
        .toList();
  }

  double _calcRelevance(MemoryEntryRow row, String query) {
    final lowerQuery = query.toLowerCase();
    double score = 0.0;

    if (row.title.toLowerCase().contains(lowerQuery)) score += 3.0;
    if (row.summary.toLowerCase().contains(lowerQuery)) score += 2.0;
    if (row.tags.toLowerCase().contains(lowerQuery)) score += 1.5;
    score += row.importance * 0.2;

    return score;
  }

  MemoryEntry _fromRow(MemoryEntryRow row) {
    return MemoryEntry(
      id: row.id,
      agentId: row.agentId,
      level: row.level,
      title: row.title,
      filePath: row.filePath,
      summary: row.summary,
      type: row.type,
      tags: row.tags,
      importance: row.importance,
      status: row.status,
      source: row.source,
      createdAt: row.createdAt.toIso8601String(),
      updatedAt: row.updatedAt.toIso8601String(),
    );
  }
}
