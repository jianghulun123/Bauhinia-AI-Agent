import 'package:drift/drift.dart';

import '../database/app_database.dart';

class AgentRepository {
  final AppDatabase _db;

  const AgentRepository(this._db);

  Future<List<AgentRow>> list() {
    return (_db.select(_db.agents)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<AgentRow?> get(int id) {
    return (_db.select(_db.agents)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<AgentRow?> getDefault() async {
    final enabled = await (_db.select(_db.agents)
          ..where((t) => t.enabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
    if (enabled != null) {
      return enabled;
    }
    return (_db.select(_db.agents)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> create(AgentsCompanion agent) {
    return _db.into(_db.agents).insert(agent);
  }

  Future<int> updateAgent(int id, AgentsCompanion agent) {
    return (_db.update(_db.agents)..where((t) => t.id.equals(id))).write(agent);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.agents)..where((t) => t.id.equals(id))).go();
  }
}
