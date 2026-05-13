import 'package:drift/drift.dart';

import '../database/app_database.dart';

class MemoryRepository {
  final AppDatabase _db;

  const MemoryRepository(this._db);

  Future<List<MemoryEntryRow>> list({int? agentId, String? level}) {
    final query = _db.select(_db.memoryEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    if (agentId != null) {
      query.where((t) => t.agentId.equals(agentId));
    }
    if (level != null && level.isNotEmpty) {
      query.where((t) => t.level.equals(level));
    }
    return query.get();
  }

  Future<MemoryEntryRow?> get(int id) {
    return (_db.select(_db.memoryEntries)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> create(MemoryEntriesCompanion memory) {
    return _db.into(_db.memoryEntries).insert(memory);
  }

  Future<int> updateMemory(int id, MemoryEntriesCompanion memory) {
    return (_db.update(_db.memoryEntries)..where((t) => t.id.equals(id)))
        .write(memory);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.memoryEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<int> cleanL1(int agentId) {
    return (_db.delete(_db.memoryEntries)
          ..where((t) => t.agentId.equals(agentId) & t.level.equals('L1')))
        .go();
  }

  Future<List<MemoryEntryRow>> search(int agentId, String query, {int limit = 5}) {
    final term = '%$query%';
    return (_db.select(_db.memoryEntries)
          ..where((t) =>
              t.agentId.equals(agentId) &
              t.status.equals('active') &
              (t.title.like(term) | t.summary.like(term) | t.tags.like(term)))
          ..orderBy([
            (t) => OrderingTerm.desc(t.importance),
            (t) => OrderingTerm.desc(t.updatedAt),
          ])
          ..limit(limit * 2))
        .get();
  }
}
