import '../app_database.dart';
import '../sync_meta_writer.dart';

abstract class BaseRepository {
  const BaseRepository(this.db);

  final AppDatabase db;

  SyncMetaWriter get syncMeta => SyncMetaWriter(db);

  Future<T> transaction<T>(Future<T> Function() action) {
    return db.transaction(action);
  }
}
