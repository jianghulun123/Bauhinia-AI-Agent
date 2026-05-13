import 'package:drift/drift.dart';

import '../database/app_database.dart';

class ModelRepository {
  final AppDatabase _db;

  const ModelRepository(this._db);

  Future<List<ModelCatalogRow>> listByChannel(int channelId) {
    return (_db.select(_db.modelCatalog)
          ..where((t) => t.channelId.equals(channelId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<ModelCatalogRow?> get(int id) {
    return (_db.select(_db.modelCatalog)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ModelCatalogRow?> findByProviderModelId({
    required int channelId,
    required String providerModelId,
  }) {
    return (_db.select(_db.modelCatalog)
          ..where(
            (t) =>
                t.channelId.equals(channelId) &
                t.providerModelId.equals(providerModelId),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> create(ModelCatalogCompanion model) {
    return _db.into(_db.modelCatalog).insert(model);
  }

  Future<int> updateModel(int id, ModelCatalogCompanion model) {
    return (_db.update(_db.modelCatalog)..where((t) => t.id.equals(id)))
        .write(model);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.modelCatalog)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteByChannel(int channelId) {
    return (_db.delete(_db.modelCatalog)
          ..where((t) => t.channelId.equals(channelId)))
        .go();
  }
}
