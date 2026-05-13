import 'package:drift/drift.dart';

import '../database/app_database.dart';

class SessionRepository {
  final AppDatabase _db;

  const SessionRepository(this._db);

  Future<List<SessionRow>> listByAgent(int agentId) {
    return (_db.select(_db.sessions)
          ..where((t) => t.agentId.equals(agentId))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<SessionRow?> get(int id) {
    return (_db.select(_db.sessions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<SessionRow?> getLatest(int agentId) async {
    return (_db.select(_db.sessions)
          ..where((t) => t.agentId.equals(agentId))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> create(SessionsCompanion session) {
    return _db.into(_db.sessions).insert(session);
  }

  Future<void> updateTitle(int id, String title) {
    return (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(
          SessionsCompanion(
            title: Value(title),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> updateMessages(int id, String messagesJson) {
    return (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(
          SessionsCompanion(
            messagesJson: Value(messagesJson),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();
  }
}
