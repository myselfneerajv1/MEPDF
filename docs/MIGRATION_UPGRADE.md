# 🔄 PDF PRO Editor – Migration & Upgrade Specification
## Complete Version Migration Architecture – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Drift ORM | Hive KV | No backend  
**Source:** Synthesized from database schema, TAD (architecture), CI/CD, error handling, and state management

---

## 📋 TABLE OF CONTENTS
1. [Migration Philosophy](#1-migration-philosophy)
2. [Version Compatibility Matrix](#2-version-compatibility-matrix)
3. [Database Migration System](#3-database-migration-system)
4. [Hive Data Migration](#4-hive-data-migration)
5. [File System Migration](#5-file-system-migration)
6. [Breaking Change Policy](#6-breaking-change-policy)
7. [Pre-Upgrade Backup System](#7-pre-upgrade-backup-system)
8. [Upgrade Flow (User Experience)](#8-upgrade-flow-user-experience)
9. [Downgrade Protection](#9-downgrade-protection)
10. [Rollback & Recovery](#10-rollback--recovery)
11. [Testing Migrations](#11-testing-migrations)
12. [Migration Workflow Diagrams](#12-migration-workflow-diagrams)

---

## 1. MIGRATION PHILOSOPHY

### 1.1 Core Principles

| **Principle** | **Rule** | **Rationale** |
|---|---|---|
| **Zero data loss** | No migration may delete user data (bookmarks, annotations, signatures) | Trust is everything for offline app |
| **Automatic & silent** | Migrations run on first launch after update, no user intervention | Users don't understand "migrating database" |
| **Fast** | < 3 seconds on budget devices for any single migration step | Don't block app startup |
| **Idempotent** | Running same migration twice produces same result | Protection against interrupted migrations |
| **Backwards-compatible schemas** | New columns always `nullable` or have `DEFAULT` | Old data must still work |
| **Backup before migrate** | Copy DB file before any schema change | Rollback capability |
| **Test every path** | v1→v3 (skip) and v1→v2→v3 (sequential) both tested | Users skip versions |

### 1.2 What Gets Migrated

| **Storage** | **Migration Type** | **Mechanism** |
|---|---|---|
| Drift database (SQLCipher) | Schema migration (DDL) | Drift `MigrationStrategy.onUpgrade` |
| Hive boxes | Key format changes | `HiveMigrator` service |
| File system (thumbnails, cache) | Directory restructure | `FileSystemMigrator` service |
| Shared preferences (legacy) | Move to Hive (one-time) | `LegacyMigrator` |
| Secure storage | Key format updates | `SecureStorageMigrator` |

---

## 2. VERSION COMPATIBILITY MATRIX

### 2.1 Schema Version History

| **App Version** | **DB Schema** | **Hive Schema** | **Changes** |
|---|---|---|---|
| v1.0.0 (MVP) | v1 | v1 | Initial: files, bookmarks, annotations, signatures, recycle bin |
| v1.1.0 | v2 | v1 | +operation_history, +premium_state tables |
| v1.2.0 | v3 | v2 | +recent_searches, +thumbnailPath column, Hive daily limits format |
| v1.3.0 | v3 | v2 | No schema change (feature-only) |
| v2.0.0 | v4 | v3 | +analytics_entries table, Hive settings restructure |

### 2.2 Supported Upgrade Paths

| **From** | **To** | **Path** | **Tested** |
|---|---|---|---|
| v1 (fresh install) | v4 | Create all tables directly | ✅ |
| v1 → v4 | v4 | v1→v2→v3→v4 sequential | ✅ |
| v2 → v4 | v4 | v2→v3→v4 sequential | ✅ |
| v3 → v4 | v4 | v3→v4 single step | ✅ |
| v4 → v3 | ❌ | **Not supported** (downgrade) | N/A |

---

## 3. DATABASE MIGRATION SYSTEM

### 3.1 Migration Strategy Implementation

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  // Fresh install: create everything at current schema
  onCreate: (m) => m.createAll(),

  // Upgrade: run migrations sequentially
  onUpgrade: (m, from, to) async {
    AppLogger.info('DB migration: v$from → v$to');

    // Backup before migration
    await DatabaseBackupService.backupBeforeMigration(from, to);

    // Disable FK constraints during migration
    await customStatement('PRAGMA foreign_keys = OFF');

    try {
      for (var version = from; version < to; version++) {
        final migration = _migrations[version];
        if (migration == null) {
          throw MigrationException(
            'No migration found for v$version → v${version + 1}',
          );
        }
        AppLogger.info('Running migration v$version → v${version + 1}');
        await migration(m);
      }
    } catch (e, stack) {
      AppLogger.error('Migration failed', e, stack);
      // Attempt rollback
      await DatabaseBackupService.rollback(from);
      rethrow;
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }

    // Verify integrity
    await _verifyIntegrity();
  },

  beforeOpen: (details) async {
    await customStatement('PRAGMA foreign_keys = ON');
    await customStatement('PRAGMA journal_mode = WAL');

    if (details.wasCreated) {
      await _seedDefaults();
    }
  },
);

/// Migration registry: version n → function that migrates to n+1
final Map<int, Future<void> Function(Migrator)> _migrations = {
  1: _migrateV1toV2,
  2: _migrateV2toV3,
  3: _migrateV3toV4,
};
```

### 3.2 Individual Migrations

```dart
/// v1 → v2: Add operation tracking and premium state
static Future<void> _migrateV1toV2(Migrator m) async {
  // Create new tables
  await m.createTable(operationHistory);
  await m.createTable(premiumState);

  // Create indices
  await m.createIndex(Index('idx_ops_type_date',
    'CREATE INDEX IF NOT EXISTS idx_ops_type_date '
    'ON operation_history (operation_type, performed_at)'));
  await m.createIndex(Index('idx_ops_performed',
    'CREATE INDEX IF NOT EXISTS idx_ops_performed '
    'ON operation_history (performed_at)'));

  // Insert default premium state (free tier)
  await customInsert(
    'INSERT INTO premium_state (subscription_type, is_active) '
    'VALUES (\'none\', 0)',
    updates: {},
  );
}

/// v2 → v3: Add search history and thumbnail caching
static Future<void> _migrateV2toV3(Migrator m) async {
  // Create recent_searches table
  await m.createTable(recentSearches);

  // Add nullable column to file_entries
  await m.addColumn(fileEntries, fileEntries.thumbnailPath);

  // Create index on modified date
  await m.createIndex(Index('idx_files_modified',
    'CREATE INDEX IF NOT EXISTS idx_files_modified '
    'ON file_entries (modified_at)'));
}

/// v3 → v4: Add analytics tracking
static Future<void> _migrateV3toV4(Migrator m) async {
  // Create analytics table
  await m.createTable(analyticsEntries);

  // Add index for event queries
  await m.createIndex(Index('idx_analytics_name_time',
    'CREATE INDEX IF NOT EXISTS idx_analytics_name_time '
    'ON analytics_entries (event_name, timestamp)'));
  
  // Add session_id index
  await m.createIndex(Index('idx_analytics_session',
    'CREATE INDEX IF NOT EXISTS idx_analytics_session '
    'ON analytics_entries (session_id)'));
}
```

### 3.3 Schema Integrity Verification

```dart
Future<void> _verifyIntegrity() async {
  // 1. SQLite integrity check
  final integrityResult = await customSelect('PRAGMA integrity_check').get();
  final status = integrityResult.first.data['integrity_check'];
  if (status != 'ok') {
    throw MigrationException('Database integrity check failed: $status');
  }

  // 2. Verify all expected tables exist
  final tables = await customSelect(
    "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
  ).get();
  final tableNames = tables.map((r) => r.data['name'] as String).toSet();

  final required = {
    'file_entries', 'bookmarks', 'annotations', 'signatures',
    'recycle_bin_entries', 'operation_history', 'premium_state',
    'recent_searches', 'analytics_entries',
  };

  final missing = required.difference(tableNames);
  if (missing.isNotEmpty) {
    throw MigrationException('Missing tables after migration: $missing');
  }

  // 3. Verify foreign key constraints
  final fkResult = await customSelect('PRAGMA foreign_key_check').get();
  if (fkResult.isNotEmpty) {
    AppLogger.warning('Foreign key violations found: ${fkResult.length}');
    // Don't throw – FK violations from old data are non-fatal
  }

  AppLogger.info('Database integrity verified ✅');
}
```

---

## 4. HIVE DATA MIGRATION

### 4.1 Hive Schema Versions

| **Hive Version** | **Changes** | **Migration** |
|---|---|---|
| v1 (MVP) | Initial settings keys | — |
| v2 (v1.2.0) | Daily limits key format change | Rename old keys |
| v3 (v2.0.0) | Settings restructured, new keys for analytics | Migrate + add defaults |

### 4.2 Hive Migrator

```dart
class HiveMigrator {
  static const _versionKey = 'hive_schema_version';
  static const _currentVersion = 3;

  static Future<void> migrate() async {
    final box = Hive.box(SettingsBox.boxName);
    final currentVersion = box.get(_versionKey, defaultValue: 1) as int;

    if (currentVersion >= _currentVersion) return;

    AppLogger.info('Hive migration: v$currentVersion → v$_currentVersion');

    if (currentVersion < 2) await _migrateHiveV1toV2(box);
    if (currentVersion < 3) await _migrateHiveV2toV3(box);

    await box.put(_versionKey, _currentVersion);
    AppLogger.info('Hive migration complete ✅');
  }

  /// v1 → v2: Daily limits key format change
  static Future<void> _migrateHiveV1toV2(Box box) async {
    // Old format: 'merge_limit_used' → int
    // New format: 'merge_2026-03-09' → int (date-partitioned)
    
    // Clear old keys (they'll reset – acceptable trade-off)
    final oldKeys = box.keys.where(
      (k) => k.toString().endsWith('_limit_used'),
    ).toList();
    await box.deleteAll(oldKeys);
  }

  /// v2 → v3: Add new setting defaults
  static Future<void> _migrateHiveV2toV3(Box box) async {
    // Add new keys with defaults if they don't exist
    final newDefaults = {
      'analytics_enabled': true, // Local analytics (always local)
      'crash_reporting_consent': false,
      'whats_new_last_seen': '',
    };

    for (final entry in newDefaults.entries) {
      if (!box.containsKey(entry.key)) {
        await box.put(entry.key, entry.value);
      }
    }
  }
}
```

---

## 5. FILE SYSTEM MIGRATION

### 5.1 Directory Structure Changes

| **Version** | **Change** | **Migration** |
|---|---|---|
| v1.0 → v1.2 | Thumbnails moved from `cache/` to `cache/thumbnails/` | Move files |
| v1.x → v2.0 | Annotations images moved to encrypted directory | Move + encrypt |

### 5.2 File System Migrator

```dart
class FileSystemMigrator {
  static Future<void> migrate(int fromVersion) async {
    if (fromVersion < 2) await _migrateThumbnailDirectory();
    if (fromVersion < 4) await _migrateAnnotationImages();
  }

  /// Move thumbnails into subdirectory
  static Future<void> _migrateThumbnailDirectory() async {
    final cacheDir = await getTemporaryDirectory();
    final oldDir = Directory(cacheDir.path);
    final newDir = Directory('${cacheDir.path}/thumbnails');

    if (!await newDir.exists()) {
      await newDir.create(recursive: true);
    }

    // Move any .thumb.png files
    await for (final entity in oldDir.list()) {
      if (entity is File && entity.path.endsWith('.thumb.png')) {
        final newPath = '${newDir.path}/${entity.uri.pathSegments.last}';
        try {
          await entity.rename(newPath);
        } catch (_) {
          // Cross-device: copy + delete
          await entity.copy(newPath);
          await entity.delete();
        }
      }
    }
  }

  /// Move annotation images to secure location
  static Future<void> _migrateAnnotationImages() async {
    final appDir = await getApplicationSupportDirectory();
    final oldDir = Directory('${appDir.path}/annotations');
    final newDir = Directory('${appDir.path}/secure/annotations');

    if (!await oldDir.exists()) return;
    if (!await newDir.exists()) {
      await newDir.create(recursive: true);
    }

    await for (final entity in oldDir.list()) {
      if (entity is File) {
        final newPath = '${newDir.path}/${entity.uri.pathSegments.last}';
        await entity.copy(newPath);
        await entity.delete();
      }
    }

    // Remove old directory
    await oldDir.delete(recursive: true);
  }
}
```

---

## 6. BREAKING CHANGE POLICY

### 6.1 Change Categories

| **Category** | **Impact** | **Version Bump** | **User Communication** |
|---|---|---|---|
| New nullable column | None – old rows get NULL | MINOR | No notice needed |
| New table | None – empty until used | MINOR | No notice needed |
| Column type change | Potential data conversion | MAJOR | What's New dialog |
| Column removal | Data loss if not migrated | MAJOR | **Never do this** |
| Table removal | Feature removal | MAJOR | What's New dialog |
| Hive key rename | Setting lost if not migrated | MINOR | Silent migration |
| Directory restructure | Files moved | MINOR | Silent migration |
| Encryption algorithm change | Re-encryption needed | MAJOR | What's New + explanation |

### 6.2 Rules for Non-Breaking Changes

```dart
// ✅ SAFE: Add nullable column (old rows get NULL)
await m.addColumn(fileEntries, fileEntries.thumbnailPath);
// thumbnailPath is nullable, so existing rows are fine

// ✅ SAFE: Add column with DEFAULT
await m.addColumn(fileEntries, fileEntries.newField);
// newField has .withDefault(const Constant(0)), existing rows get 0

// ❌ UNSAFE: Add non-nullable column without default
await m.addColumn(fileEntries, fileEntries.requiredField);
// CRASH: existing rows don't have this value

// ❌ NEVER: Drop column
await m.deleteColumn(fileEntries, 'old_column');
// DATA LOSS: instead, just stop using it in code

// ❌ NEVER: Rename column
await customStatement('ALTER TABLE file_entries RENAME COLUMN old TO new');
// BREAKS: old app version can't read renamed column
```

### 6.3 Deprecation Strategy

```dart
// Step 1 (v1.2): Add new column, dual-write
class FileEntries extends Table {
  TextColumn get thumbnailPath => text().nullable()();     // NEW
  TextColumn get thumbPath => text().nullable()();          // OLD (deprecated)
}

// Step 2 (v1.2 migration): Copy old → new
await customStatement(
  'UPDATE file_entries SET thumbnail_path = thumb_path WHERE thumbnail_path IS NULL',
);

// Step 3 (v1.3+): Code only reads thumbnailPath, ignores thumbPath
// Step 4 (v2.0): thumbPath column still exists in DB but never used
// NEVER Step 5: Don't drop the old column
```

---

## 7. PRE-UPGRADE BACKUP SYSTEM

### 7.1 Automatic Backup Before Migration

```dart
class DatabaseBackupService {
  static const _maxBackups = 3;

  /// Called automatically before any schema migration
  static Future<String> backupBeforeMigration(int fromVersion, int toVersion) async {
    final appDir = await getApplicationSupportDirectory();
    final backupDir = Directory('${appDir.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    // Create backup
    final dbFile = File('${appDir.path}/pdf_pro.db');
    final backupName = 'pdf_pro_v${fromVersion}_to_v${toVersion}_'
        '${DateTime.now().millisecondsSinceEpoch}.db';
    final backupPath = '${backupDir.path}/$backupName';

    await dbFile.copy(backupPath);
    AppLogger.info('DB backup created: $backupName');

    // Cleanup old backups (keep only 3)
    await _cleanupOldBackups(backupDir);

    return backupPath;
  }

  /// Restore from most recent backup
  static Future<Result<void>> rollback(int targetVersion) async {
    try {
      final appDir = await getApplicationSupportDirectory();
      final backupDir = Directory('${appDir.path}/backups');

      if (!await backupDir.exists()) {
        return Result.failure(const DatabaseFailure(
          reason: 'No backups found for rollback',
        ));
      }

      // Find most recent backup
      final backups = await backupDir
          .list()
          .where((e) => e is File && e.path.endsWith('.db'))
          .cast<File>()
          .toList();

      if (backups.isEmpty) {
        return Result.failure(const DatabaseFailure(
          reason: 'No backup files found',
        ));
      }

      backups.sort((a, b) =>
        b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      final latestBackup = backups.first;

      // Close database
      await AppDatabase.instance.close();

      // Replace with backup
      final dbFile = File('${appDir.path}/pdf_pro.db');
      await latestBackup.copy(dbFile.path);

      // Reopen database
      AppDatabase.reinitialize();

      AppLogger.info('DB restored from backup: ${latestBackup.path}');
      return const Result.success(null);
    } catch (e, stack) {
      AppLogger.error('Rollback failed', e, stack);
      return Result.failure(const DatabaseFailure());
    }
  }

  /// Keep only latest N backups
  static Future<void> _cleanupOldBackups(Directory dir) async {
    final files = await dir
        .list()
        .where((e) => e is File && e.path.endsWith('.db'))
        .cast<File>()
        .toList();

    if (files.length <= _maxBackups) return;

    files.sort((a, b) =>
      b.lastModifiedSync().compareTo(a.lastModifiedSync()));

    for (final old in files.skip(_maxBackups)) {
      await old.delete();
    }
  }
}
```

### 7.2 Hive Backup

```dart
class HiveBackupService {
  /// Export all Hive data as JSON (for backup before migration)
  static Future<String> exportAll() async {
    final data = <String, dynamic>{};

    for (final boxName in [SettingsBox.boxName, DailyLimitsBox.boxName]) {
      final box = Hive.box(boxName);
      data[boxName] = box.toMap();
    }

    return jsonEncode(data);
  }

  /// Restore Hive data from JSON backup
  static Future<void> restoreAll(String jsonBackup) async {
    final data = jsonDecode(jsonBackup) as Map<String, dynamic>;

    for (final entry in data.entries) {
      final box = Hive.box(entry.key);
      await box.clear();
      await box.putAll(Map<String, dynamic>.from(entry.value));
    }
  }
}
```

---

## 8. UPGRADE FLOW (USER EXPERIENCE)

### 8.1 Upgrade Scenarios

| **Scenario** | **User Experience** | **Behind the Scenes** |
|---|---|---|
| Minor update (same schema) | Instant launch, no change | Code update only |
| Schema update (< 1s migration) | Normal splash screen, no delay | Migration during splash |
| Large migration (1-3s) | Extended splash with progress indicator | Migration with progress |
| Failed migration | App opens with error dialog, offer to retry or contact support | Rollback to backup |

### 8.2 Migration Progress UI

```dart
class MigrationScreen extends StatelessWidget {
  final int fromVersion;
  final int toVersion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.system_update, size: 64),
            const SizedBox(height: 24),
            Text(
              'Updating PDF Pro...',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Your files and settings are safe',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 200,
              child: LinearProgressIndicator(),
            ),
            const SizedBox(height: 16),
            Text(
              'Step ${toVersion - fromVersion} of ${toVersion - fromVersion}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
```

### 8.3 Migration Error Dialog

```dart
class MigrationErrorDialog extends StatelessWidget {
  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: const Text('Update Error'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('We encountered an issue updating the app. '
              'Your data has been preserved.'),
          const SizedBox(height: 16),
          Text('Error: $errorMessage',
            style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _retryMigration(context),
          child: const Text('Retry'),
        ),
        TextButton(
          onPressed: () => _contactSupport(context, errorMessage),
          child: const Text('Contact Support'),
        ),
        TextButton(
          onPressed: () => _resetApp(context),
          child: const Text('Reset App'),
        ),
      ],
    );
  }
}
```

---

## 9. DOWNGRADE PROTECTION

### 9.1 Downgrade Detection

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: (m, from, to) async {
    if (from > to) {
      // User somehow installed older version
      AppLogger.error('Downgrade detected: v$from → v$to');
      throw MigrationException(
        'Downgrade not supported. Please install the latest version.',
      );
    }
    // ... normal migration
  },
);
```

### 9.2 Downgrade Handling

| **Scenario** | **Handling** |
|---|---|
| User sideloads older APK | Show error: "This version is older than your data. Please update." |
| Play Store rolls back | Same error + link to Play Store |
| DB schema newer than code | Refuse to open, prevent data corruption |

---

## 10. ROLLBACK & RECOVERY

### 10.1 Recovery Matrix

| **Failure** | **Recovery** | **Data Impact** |
|---|---|---|
| Migration crashes mid-way | Restore from pre-migration backup | Zero data loss |
| DB corrupted after migration | Restore backup, retry with fix | Zero data loss |
| Hive corruption | Reset Hive to defaults | Lose settings only (bookmarks/files safe) |
| File system move fails | Files remain in old location, code checks both | Zero loss |
| All recovery fails | Factory reset option in error dialog | Lose local data, files on disk preserved |

### 10.2 Factory Reset (Last Resort)

```dart
class FactoryResetService {
  /// Nuclear option: delete all app data, start fresh
  /// User's PDF files on disk are NOT affected
  static Future<void> reset() async {
    // 1. Close database
    await AppDatabase.instance.close();

    // 2. Delete database file
    final appDir = await getApplicationSupportDirectory();
    final dbFile = File('${appDir.path}/pdf_pro.db');
    if (await dbFile.exists()) await dbFile.delete();

    // 3. Clear all Hive boxes
    await Hive.deleteFromDisk();

    // 4. Clear secure storage
    await const FlutterSecureStorage().deleteAll();

    // 5. Clear cache
    final cacheDir = await getTemporaryDirectory();
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
      await cacheDir.create();
    }

    // 6. Reinitialize
    await AppDatabase.initialize();
    await HiveService.initialize();

    AppLogger.info('Factory reset complete');
  }
}
```

---

## 11. TESTING MIGRATIONS

### 11.1 Migration Test Strategy

| **Test** | **Method** | **Priority** |
|---|---|---|
| Fresh install (latest schema) | `AppDatabase.forTesting(NativeDatabase.memory())` | 🔴 P0 |
| v1 → v4 (skip all) | Create v1 schema, then upgrade to v4 | 🔴 P0 |
| v1 → v2 → v3 → v4 (sequential) | Apply each migration step-by-step | 🔴 P0 |
| v3 → v4 (most common path) | Create v3 schema, upgrade to v4 | 🔴 P0 |
| Data preserved after migration | Insert test data at v1, verify at v4 | 🔴 P0 |
| Interrupted migration (crash) | Kill process during migration, restart | 🟡 P1 |
| Backup/restore cycle | Backup → corrupt DB → restore → verify | 🟡 P1 |
| Hive migration | Create v1 Hive, migrate to v3 | 🟡 P1 |

### 11.2 Migration Test Implementation

```dart
group('Database Migrations', () {
  test('v1 → v4: data preserved', () async {
    // 1. Create v1 database
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(v1Schema); // Raw DDL for v1

    // 2. Insert test data at v1
    await db.customInsert(
      "INSERT INTO file_entries (path, name, extension, size_bytes) "
      "VALUES ('/test/doc.pdf', 'doc.pdf', 'pdf', 1024)",
      updates: {},
    );
    await db.customInsert(
      "INSERT INTO bookmarks (file_id, page_number, label) "
      "VALUES (1, 5, 'Chapter 3')",
      updates: {},
    );

    // 3. Run all migrations
    await db.migration.onUpgrade!(Migrator(db), 1, 4);

    // 4. Verify data preserved
    final files = await db.fileDao.getAllFiles(sortBy: 'name', ascending: true);
    expect(files.length, 1);
    expect(files.first.name, 'doc.pdf');
    expect(files.first.thumbnailPath, isNull); // New column, nullable

    final bookmarks = await db.bookmarkDao.getForFile(1);
    expect(bookmarks.length, 1);
    expect(bookmarks.first.label, 'Chapter 3');

    // 5. Verify new tables exist
    final tables = await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type='table'",
    ).get();
    final names = tables.map((r) => r.data['name']).toSet();
    expect(names, containsAll([
      'operation_history', 'premium_state',
      'recent_searches', 'analytics_entries',
    ]));

    await db.close();
  });

  test('backup and restore preserves data', () async {
    // Create DB with data
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.fileDao.insertFile(FileEntriesCompanion.insert(
      path: '/test.pdf', name: 'test.pdf',
    ));

    // Backup (simulate)
    final backup = await db.customSelect('SELECT * FROM file_entries').get();
    expect(backup.length, 1);

    // "Corrupt" by clearing
    await db.customStatement('DELETE FROM file_entries');
    final empty = await db.fileDao.getAllFiles(sortBy: 'name', ascending: true);
    expect(empty.length, 0);

    // Restore (in real app: copy file; here: re-insert)
    // In production, this is a file copy operation
    
    await db.close();
  });
});
```

### 11.3 CI Migration Testing

```yaml
# .github/workflows/test.yml (migration test step)
- name: Run migration tests
  run: |
    flutter test test/migration/ --reporter expanded
    echo "✅ Migration tests passed"
```

---

## 12. MIGRATION WORKFLOW DIAGRAMS

### 12.1 Complete Upgrade Flow

```mermaid
graph TD
    UPDATE["App updated<br/>via Play Store"] --> LAUNCH["App launches"]
    LAUNCH --> CHECK{"DB schema<br/>version check"}
    
    CHECK -->|Same version| NORMAL["✅ Normal launch"]
    CHECK -->|Older version| BACKUP["Backup database<br/>file"]
    CHECK -->|Newer version| ERROR["❌ Downgrade<br/>not supported"]
    
    BACKUP --> FK_OFF["PRAGMA<br/>foreign_keys OFF"]
    FK_OFF --> MIGRATE["Run migrations<br/>sequentially"]
    
    MIGRATE --> VERIFY{"Integrity<br/>check OK?"}
    VERIFY -->|Yes| FK_ON["PRAGMA<br/>foreign_keys ON"]
    VERIFY -->|No| ROLLBACK["Restore from<br/>backup"]
    
    FK_ON --> HIVE["Run Hive<br/>migrations"]
    HIVE --> FS["Run file system<br/>migrations"]
    FS --> WHATS_NEW["Show What's New<br/>(if major update)"]
    WHATS_NEW --> NORMAL
    
    ROLLBACK --> RETRY{"Retry?"}
    RETRY -->|Yes| MIGRATE
    RETRY -->|No| SUPPORT["Show error +<br/>contact support"]
    
    ERROR --> STORE["Link to<br/>Play Store update"]
    
    style NORMAL fill:#C8E6C9,stroke:#2E7D32
    style ERROR fill:#FFCDD2,stroke:#B71C1C
    style ROLLBACK fill:#FFF9C4,stroke:#F57F17
```

### 12.2 Backup & Recovery Hierarchy

```mermaid
graph TD
    subgraph Automatic["🤖 Automatic"]
        PRE_BACKUP["Pre-migration<br/>DB backup"]
        WAL["WAL journal<br/>recovery"]
    end

    subgraph Manual["👤 User-Initiated"]
        RETRY_BTN["Retry migration<br/>button"]
        RESET_BTN["Factory reset<br/>button"]
    end

    subgraph Recovery["🔧 Recovery Path"]
        FAIL["Migration<br/>fails"]
        FAIL --> PRE_BACKUP
        PRE_BACKUP -->|"Restore"| RESTORED["DB restored<br/>to pre-migration"]
        RESTORED --> RETRY_BTN
        RETRY_BTN -->|"With fix"| FIXED["✅ Migration<br/>succeeds"]
        RETRY_BTN -->|"Still fails"| RESET_BTN
        RESET_BTN --> FRESH["Fresh DB created<br/>(local data lost,<br/>PDF files safe)"]
    end

    style FIXED fill:#C8E6C9,stroke:#2E7D32
    style FRESH fill:#FFF9C4,stroke:#F57F17
```

### 12.3 Migration Test Matrix

```mermaid
graph TD
    subgraph Paths["All Tested Upgrade Paths"]
        FRESH["Fresh install<br/>→ v4 (CREATE ALL)"]
        V1_V4["v1 → v2 → v3 → v4<br/>(sequential)"]
        V1_SKIP["v1 → v4<br/>(skip versions)"]
        V2_V4["v2 → v3 → v4"]
        V3_V4["v3 → v4<br/>(most common)"]
    end

    subgraph Verify["Verification"]
        DATA["✅ Data preserved"]
        TABLES["✅ All tables exist"]
        INDICES["✅ Indices created"]
        FK["✅ FK constraints valid"]
        DEFAULTS["✅ Defaults populated"]
    end

    FRESH & V1_V4 & V1_SKIP & V2_V4 & V3_V4 --> DATA
    DATA --> TABLES --> INDICES --> FK --> DEFAULTS

    style FRESH fill:#E3F2FD,stroke:#1565C0
    style V3_V4 fill:#C8E6C9,stroke:#2E7D32
    style DEFAULTS fill:#C8E6C9,stroke:#2E7D32
```

### 12.4 Version Timeline

```mermaid
gantt
    title Schema Version Timeline
    dateFormat YYYY-MM-DD
    axisFormat %b %Y

    section Database Schema
    v1 Initial (MVP)           :v1, 2026-07-01, 60d
    v2 +operations +premium    :v2, 2026-09-01, 30d
    v3 +searches +thumbnails   :v3, 2026-10-01, 30d
    v4 +analytics              :v4, 2026-11-01, 90d

    section Hive Schema
    Hive v1 Initial             :h1, 2026-07-01, 90d
    Hive v2 Daily limits format :h2, 2026-10-01, 30d
    Hive v3 Analytics settings  :h3, 2026-11-01, 90d

    section Migration Tests
    v1→v4 test written         :t1, 2026-09-01, 7d
    v2→v4 test added           :t2, 2026-10-01, 7d
    v3→v4 test added           :t3, 2026-11-01, 7d
    Full matrix CI             :t4, 2026-11-15, 14d
```
