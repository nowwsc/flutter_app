import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'database_migrations.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Books,
    Chapters,
    Nodes,
    ErrorRecords,
    ReviewLogs,
    Variants,
    SyncMetas,
    Drafts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : super(
        driftDatabase(
          name: 'cuoti_wisdom_tree',
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
            shareAcrossIsolates: true,
          ),
        ),
      );

  AppDatabase.withExecutor(super.executor);

  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => DatabaseMigrations.latestVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: DatabaseMigrations.upgrade,
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
