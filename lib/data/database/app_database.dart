/// Main Drift database with all tables and DAOs.
///
/// References: DATABASE_SCHEMA.md §1, MIGRATION_UPGRADE.md §3
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_logger.dart';
import 'tables/file_entries.dart';
import 'tables/bookmarks.dart';
import 'tables/annotations.dart';
import 'tables/signatures.dart';
import 'tables/recycle_bin_entries.dart';
import 'tables/operation_history.dart';
import 'tables/recent_searches.dart';
import 'tables/analytics_entries.dart';
import 'daos/file_dao.dart';
import 'daos/bookmark_dao.dart';
import 'daos/operation_history_dao.dart';
import 'daos/recycle_bin_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    FileEntries,
    Bookmarks,
    Annotations,
    Signatures,
    RecycleBinEntries,
    OperationHistory,
    RecentSearches,
    AnalyticsEntries,
  ],
  daos: [
    FileDao,
    BookmarkDao,
    OperationHistoryDao,
    RecycleBinDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  /// Singleton instance
  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase._();

  /// For testing with in-memory database
  AppDatabase.forTesting(super.e);

  /// Reset instance (used after factory reset)
  static void reset() {
    _instance?.close();
    _instance = null;
  }

  @override
  int get schemaVersion => AppConstants.dbVersion; // Currently 1

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          AppLogger.info('Creating database schema v$schemaVersion');
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          AppLogger.info('Migrating database v$from → v$to');
          // Future migrations will be added here
          // See MIGRATION_UPGRADE.md §3 for full plan
        },
        beforeOpen: (details) async {
          // Enable foreign keys
          await customStatement('PRAGMA foreign_keys = ON');

          if (details.wasCreated) {
            AppLogger.info('Database created successfully');
          }
        },
      );
}

/// Open a native SQLite connection in the app's support directory
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, AppConstants.dbName));
    AppLogger.info('Database path: ${file.path}');
    return NativeDatabase.createInBackground(file);
  });
}
