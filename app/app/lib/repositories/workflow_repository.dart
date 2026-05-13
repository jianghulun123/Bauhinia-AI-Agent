import 'package:drift/drift.dart';

import '../database/app_database.dart';

class WorkflowRepository {
  final AppDatabase _db;

  const WorkflowRepository(this._db);

  Future<List<WorkflowRow>> list() {
    return (_db.select(_db.workflows)..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<WorkflowRow?> get(int id) {
    return (_db.select(_db.workflows)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> create(WorkflowsCompanion workflow) {
    return _db.into(_db.workflows).insert(workflow);
  }

  Future<int> updateWorkflow(int id, WorkflowsCompanion workflow) {
    return (_db.update(_db.workflows)..where((t) => t.id.equals(id)))
        .write(workflow);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.workflows)..where((t) => t.id.equals(id))).go();
  }
}
