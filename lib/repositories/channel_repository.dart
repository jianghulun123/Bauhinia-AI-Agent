import 'package:drift/drift.dart';

import '../database/app_database.dart';

class ChannelRepository {
  final AppDatabase _db;

  const ChannelRepository(this._db);

  Future<List<ModelChannelRow>> list() {
    return (_db.select(_db.modelChannels)
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<ModelChannelRow?> get(int id) {
    return (_db.select(_db.modelChannels)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> create(ModelChannelsCompanion channel) {
    return _db.into(_db.modelChannels).insert(channel);
  }

  Future<int> updateChannel(int id, ModelChannelsCompanion channel) {
    return (_db.update(_db.modelChannels)..where((t) => t.id.equals(id)))
        .write(channel);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.modelChannels)..where((t) => t.id.equals(id))).go();
  }
}
