# 🗄️ PDF PRO Editor – Database Schema Specification
## Complete Drift/SQLCipher Schema – Extended Edition

**Version:** 7.1.0 | **Last Updated:** March 2026  
**Context:** Offline-first Flutter app | Drift ORM + SQLCipher encryption | Hive for KV  
**Source:** Synthesized from enhanced TAD (data layer), PRD (features), error handling, and security documents

---

## 📋 TABLE OF CONTENTS
1. [Database Strategy](#1-database-strategy)
2. [Schema Overview & ERD](#2-schema-overview--erd)
3. [Table Definitions (Drift)](#3-table-definitions-drift)
4. [Hive Box Definitions](#4-hive-box-definitions)
5. [Index Strategy](#5-index-strategy)
6. [Query Catalog](#6-query-catalog)
7. [Data Access Objects (DAOs)](#7-data-access-objects-daos)
8. [Migration Strategy](#8-migration-strategy)
9. [Seed Data & Defaults](#9-seed-data--defaults)
10. [Backup & Recovery](#10-backup--recovery)
11. [Performance Considerations](#11-performance-considerations)
12. [Schema Workflow Diagrams](#12-schema-workflow-diagrams)

---

## 1. DATABASE STRATEGY

### 1.1 Storage Decision Matrix

| **Data** | **Storage** | **Why** |
|---|---|---|
| File metadata, bookmarks, annotations, recycle bin | **Drift (SQLCipher)** | Relational data with queries, joins, indices |
| User settings, theme, preferences | **Hive** | Simple KV pairs, instant read, no encryption needed |
| Encryption keys, PIN hash | **flutter_secure_storage** | Hardware-backed Keystore |
| Thumbnails, cache | **File system** (temp dir) | Binary blobs, LRU eviction |
| PDF files | **File system** (user storage) | Large binary, user-controlled location |

### 1.2 Drift Configuration

```dart
// lib/core/database/app_database.dart
@DriftDatabase(
  tables: [
    FileEntries,
    Bookmarks,
    Annotations,
    Signatures,
    RecycleBinEntries,
    RecentSearches,
    OperationHistory,
    PremiumState,
  ],
  daos: [
    FileDao,
    BookmarkDao,
    AnnotationDao,
    SignatureDao,
    RecycleBinDao,
    OperationHistoryDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openEncryptedConnection());

  // For testing with in-memory database
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      await customStatement('PRAGMA foreign_keys = OFF');
      if (from < 2) await _migrateV1toV2(m);
      if (from < 3) await _migrateV2toV3(m);
      await customStatement('PRAGMA foreign_keys = ON');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openEncryptedConnection() {
    return NativeDatabase.createInBackground(
      File('${appSupportDir.path}/pdf_pro.db'),
      setup: (db) {
        final key = KeyManager.getDatabaseKeySync();
        db.execute("PRAGMA key = \"x'${hex.encode(key)}'\"");
        db.execute('PRAGMA cipher_page_size = 4096');
        db.execute('PRAGMA kdf_iter = 256000');
        db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512');
        db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512');
        db.execute('PRAGMA foreign_keys = ON');
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
      },
    );
  }
}
```

---

## 2. SCHEMA OVERVIEW & ERD

### 2.1 Entity Relationship Diagram

```mermaid
erDiagram
    FILE_ENTRIES ||--o{ BOOKMARKS : "has"
    FILE_ENTRIES ||--o{ ANNOTATIONS : "has"
    FILE_ENTRIES ||--o| RECYCLE_BIN_ENTRIES : "moved_to"
    FILE_ENTRIES ||--o{ OPERATION_HISTORY : "involved_in"
    SIGNATURES ||--o{ ANNOTATIONS : "used_in"

    FILE_ENTRIES {
        int id PK
        text path UK
        text name
        text extension
        int sizeBytes
        int pageCount
        bool isFavorite
        bool isPasswordProtected
        text thumbnailPath
        datetime createdAt
        datetime lastOpenedAt
        datetime modifiedAt
    }

    BOOKMARKS {
        int id PK
        int fileId FK
        int pageNumber
        text label
        datetime createdAt
    }

    ANNOTATIONS {
        int id PK
        int fileId FK
        int pageNumber
        text type
        text jsonData
        int signatureId FK
        datetime createdAt
        datetime modifiedAt
    }

    SIGNATURES {
        int id PK
        text label
        text type
        text dataPath
        datetime createdAt
    }

    RECYCLE_BIN_ENTRIES {
        int id PK
        int originalFileId FK
        text originalPath
        text recyclePath
        datetime deletedAt
        datetime expiresAt
    }

    RECENT_SEARCHES {
        int id PK
        text query
        datetime searchedAt
    }

    OPERATION_HISTORY {
        int id PK
        text operationType
        int fileId FK
        text details
        bool success
        int durationMs
        datetime performedAt
    }

    PREMIUM_STATE {
        int id PK
        text subscriptionType
        text purchaseToken
        datetime purchasedAt
        datetime expiresAt
        bool isActive
    }
```

### 2.2 Table Summary

| **Table** | **Purpose** | **Rows (est.)** | **Queries/Day** | **Critical?** |
|---|---|---|---|---|
| `file_entries` | All known PDF files | 50-500 | 50-200 | 🔴 Yes |
| `bookmarks` | User bookmarks per file | 0-200 | 10-50 | 🟡 Medium |
| `annotations` | All annotations per file/page | 0-500 | 20-100 | 🔴 Yes |
| `signatures` | Saved signature images/text | 0-10 | 1-5 | 🟡 Medium |
| `recycle_bin_entries` | Soft-deleted files | 0-50 | 1-5 | 🟡 Medium |
| `recent_searches` | Last 20 search queries | 0-20 | 5-20 | 🟢 Low |
| `operation_history` | Tool usage log (local only) | 0-1000 | 5-30 | 🟢 Low |
| `premium_state` | Subscription status | 1 | 5-10 | 🔴 Yes |

---

## 3. TABLE DEFINITIONS (DRIFT)

### 3.1 FileEntries

```dart
/// Primary table: tracks all PDF files the app knows about
class FileEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Absolute path to file (unique constraint)
  TextColumn get path => text().unique()();
  
  /// Display name (extracted from path)
  TextColumn get name => text().withLength(min: 1, max: 255)();
  
  /// File extension (pdf, jpg, png)
  TextColumn get extension => text().withLength(max: 10).withDefault(const Constant('pdf'))();
  
  /// File size in bytes
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  
  /// Number of pages (0 if unknown/not-pdf)
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  
  /// User marked as favorite
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  
  /// Whether file requires password to open
  BoolColumn get isPasswordProtected => boolean().withDefault(const Constant(false))();
  
  /// Path to cached thumbnail image
  TextColumn get thumbnailPath => text().nullable()();
  
  /// When the file was first discovered/imported
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// When the file was last opened by user
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  
  /// When the file content was last modified
  DateTimeColumn get modifiedAt => dateTime().nullable()();
}
```

### 3.2 Bookmarks

```dart
/// User-created bookmarks (page markers within a PDF)
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Reference to file_entries.id
  IntColumn get fileId => integer().references(FileEntries, #id,
    onDelete: KeyAction.cascade, // Delete bookmarks when file is deleted
  )();
  
  /// 1-indexed page number
  IntColumn get pageNumber => integer()();
  
  /// User-defined label (e.g., "Chapter 3", "Important")
  TextColumn get label => text().withLength(max: 100).withDefault(const Constant(''))();
  
  /// When bookmark was created
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Prevent duplicate bookmarks on same page of same file
  @override
  List<Set<Column>> get uniqueKeys => [
    {fileId, pageNumber},
  ];
}
```

### 3.3 Annotations

```dart
/// PDF annotations: highlights, drawings, text, images, signatures
class Annotations extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Reference to file_entries.id
  IntColumn get fileId => integer().references(FileEntries, #id,
    onDelete: KeyAction.cascade,
  )();
  
  /// 1-indexed page number where annotation exists
  IntColumn get pageNumber => integer()();
  
  /// Annotation type: highlight, underline, strikethrough, freehand,
  /// text_note, image, signature, shape, stamp
  TextColumn get type => text().withLength(max: 20)();
  
  /// JSON-encoded annotation data (position, color, content, etc.)
  /// Format varies by type – see Section 3.3.1
  TextColumn get jsonData => text()();
  
  /// Optional reference to signatures.id (for signature annotations)
  IntColumn get signatureId => integer().nullable().references(Signatures, #id,
    onDelete: KeyAction.setNull,
  )();
  
  /// Timestamps
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get modifiedAt => dateTime().nullable()();
}
```

#### 3.3.1 Annotation JSON Schema

```json
// Highlight
{
  "type": "highlight",
  "rects": [{"x": 100, "y": 200, "w": 300, "h": 20}],
  "color": "#FFEB3B88",
  "opacity": 0.5
}

// Freehand Drawing
{
  "type": "freehand",
  "points": [{"x": 10, "y": 20}, {"x": 15, "y": 25}],
  "color": "#FF0000",
  "strokeWidth": 2.0,
  "opacity": 1.0
}

// Text Note
{
  "type": "text_note",
  "position": {"x": 150, "y": 300},
  "content": "Review this section",
  "fontSize": 14,
  "color": "#000000",
  "fontWeight": "normal"
}

// Image Insertion
{
  "type": "image",
  "position": {"x": 100, "y": 100},
  "size": {"w": 200, "h": 150},
  "imagePath": "cache/annotations/img_abc123.png"
}

// Signature
{
  "type": "signature",
  "position": {"x": 300, "y": 700},
  "size": {"w": 180, "h": 60},
  "signatureId": 1
}

// Shape
{
  "type": "shape",
  "shapeType": "rectangle",
  "rect": {"x": 50, "y": 50, "w": 200, "h": 100},
  "color": "#2196F3",
  "strokeWidth": 2.0,
  "filled": false
}
```

### 3.4 Signatures

```dart
/// Saved user signatures (drawn, typed, or uploaded)
class Signatures extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// User label ("My Signature", "Initials")
  TextColumn get label => text().withLength(max: 50)();
  
  /// Type: drawn, typed, uploaded
  TextColumn get type => text().withLength(max: 10)();
  
  /// Path to signature image file (encrypted storage)
  TextColumn get dataPath => text()();
  
  /// When signature was created
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
```

### 3.5 RecycleBinEntries

```dart
/// Soft-deleted files (30-day retention before permanent deletion)
class RecycleBinEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Reference to original file entry (nullable – file may already be purged)
  IntColumn get originalFileId => integer().nullable()();
  
  /// Original file path (before deletion)
  TextColumn get originalPath => text()();
  
  /// Original file name
  TextColumn get originalName => text()();
  
  /// Path to file in recycle bin directory
  TextColumn get recyclePath => text()();
  
  /// File size (for display in recycle bin UI)
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  
  /// When user deleted the file
  DateTimeColumn get deletedAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Auto-calculated: deletedAt + 30 days
  DateTimeColumn get expiresAt => dateTime()();
}
```

### 3.6 RecentSearches

```dart
/// Recent search queries for autocomplete/history
class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Search query text
  TextColumn get query => text().withLength(min: 1, max: 200).unique()();
  
  /// When this search was last performed
  DateTimeColumn get searchedAt => dateTime().withDefault(currentDateAndTime)();
}
```

### 3.7 OperationHistory

```dart
/// Local-only log of tool operations (for daily limit tracking + analytics)
class OperationHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Operation type: merge, split, compress, convert, ocr, encrypt, decrypt
  TextColumn get operationType => text().withLength(max: 20)();
  
  /// Related file (nullable for batch operations)
  IntColumn get fileId => integer().nullable().references(FileEntries, #id,
    onDelete: KeyAction.setNull,
  )();
  
  /// JSON details: input count, output size, etc.
  TextColumn get details => text().withDefault(const Constant('{}'))();
  
  /// Whether operation completed successfully
  BoolColumn get success => boolean().withDefault(const Constant(true))();
  
  /// Operation duration in milliseconds
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  
  /// Timestamp
  DateTimeColumn get performedAt => dateTime().withDefault(currentDateAndTime)();
}
```

### 3.8 PremiumState

```dart
/// Subscription and premium status tracking
class PremiumState extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Type: monthly, yearly, lifetime, none
  TextColumn get subscriptionType => text().withLength(max: 20)
      .withDefault(const Constant('none'))();
  
  /// Google Play purchase token (for verification)
  TextColumn get purchaseToken => text().nullable()();
  
  /// Product ID from Play Console
  TextColumn get productId => text().nullable()();
  
  /// When purchased
  DateTimeColumn get purchasedAt => dateTime().nullable()();
  
  /// When subscription expires (null for lifetime)
  DateTimeColumn get expiresAt => dateTime().nullable()();
  
  /// Current active status
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  
  /// Last verification timestamp
  DateTimeColumn get lastVerifiedAt => dateTime().nullable()();
}
```

---

## 4. HIVE BOX DEFINITIONS

### 4.1 Settings Box

```dart
/// Hive box for user preferences (fast KV store, no encryption needed)
class SettingsBox {
  static const String boxName = 'settings';

  // Theme
  static const String keyThemeMode = 'theme_mode';         // 'light', 'dark', 'amoled', 'system'
  static const String keyLocaleCode = 'locale_code';        // 'en', 'hi', null (system)
  
  // File Browser
  static const String keyDefaultView = 'default_view';     // 'list', 'grid'
  static const String keySortBy = 'sort_by';               // 'name', 'date', 'size'
  static const String keySortAscending = 'sort_asc';       // bool
  
  // PDF Viewer
  static const String keyDefaultZoom = 'default_zoom';     // double (1.0 = 100%)
  static const String keyScrollDirection = 'scroll_dir';   // 'vertical', 'horizontal'
  static const String keyReadingMode = 'reading_mode';     // 'day', 'night', 'sepia'
  
  // Editor
  static const String keyLastPenColor = 'last_pen_color';  // int (color value)
  static const String keyLastPenWidth = 'last_pen_width';  // double
  static const String keyLastHighlightColor = 'last_hl';   // int
  
  // Security
  static const String keyAppLockEnabled = 'app_lock';      // bool
  static const String keyAutoLockTimeout = 'lock_timeout';  // int (seconds)
  static const String keyBiometricsEnabled = 'biometrics';  // bool
  static const String keyScreenshotProtection = 'flag_secure'; // bool
  
  // App state
  static const String keyOnboardingComplete = 'onboarded';  // bool
  static const String keyLastOpenedFile = 'last_file';      // String (path)
  static const String keyLaunchCount = 'launch_count';      // int
  static const String keyFirstLaunchDate = 'first_launch';  // String (ISO date)
  static const String keyRatePromptShown = 'rate_shown';    // bool
  
  // Premium (quick-check cache, source of truth is PremiumState table)
  static const String keyIsPremiumCached = 'is_premium';    // bool
}
```

### 4.2 Daily Limits Box

```dart
/// Tracks daily free-tier usage limits (resets at midnight)
class DailyLimitsBox {
  static const String boxName = 'daily_limits';

  // Key format: 'operation_YYYY-MM-DD' → int count
  // Example: 'merge_2026-03-09' → 2

  static String key(String operation, DateTime date) =>
      '${operation}_${date.toIso8601String().substring(0, 10)}';
  
  // Limits per operation (free tier)
  static const Map<String, int> freeLimits = {
    'merge': 3,
    'split': 3,
    'compress': 5,
    'convert': 3,
    'ocr': 3,
    'encrypt': 3,
    'watermark': 2,
  };
}
```

---

## 5. INDEX STRATEGY

### 5.1 Index Definitions

```dart
// Indices are defined via @TableIndex annotation on tables
// or via raw SQL in migration

// file_entries indices
@TableIndex(name: 'idx_files_last_opened', columns: {#lastOpenedAt})
@TableIndex(name: 'idx_files_favorite', columns: {#isFavorite})
@TableIndex(name: 'idx_files_name', columns: {#name})
@TableIndex(name: 'idx_files_extension', columns: {#extension})
@TableIndex(name: 'idx_files_modified', columns: {#modifiedAt})

// bookmarks indices
@TableIndex(name: 'idx_bookmarks_file', columns: {#fileId})
@TableIndex(name: 'idx_bookmarks_file_page', columns: {#fileId, #pageNumber})

// annotations indices
@TableIndex(name: 'idx_annotations_file', columns: {#fileId})
@TableIndex(name: 'idx_annotations_file_page', columns: {#fileId, #pageNumber})

// recycle_bin indices
@TableIndex(name: 'idx_recycle_expires', columns: {#expiresAt})

// operation_history indices
@TableIndex(name: 'idx_ops_type_date', columns: {#operationType, #performedAt})
@TableIndex(name: 'idx_ops_performed', columns: {#performedAt})
```

### 5.2 Index Justification

| **Index** | **Query It Accelerates** | **Cardinality** |
|---|---|---|
| `idx_files_last_opened` | Recent files (home screen) | High – unique timestamps |
| `idx_files_favorite` | Favorites filter | Low – boolean (partial index ideal) |
| `idx_files_name` | Search by name (LIKE prefix) | High |
| `idx_bookmarks_file_page` | Get bookmarks for file+page | High (composite) |
| `idx_annotations_file_page` | Get annotations for current page | High (composite) |
| `idx_recycle_expires` | Find expired items for cleanup | High – date range scan |
| `idx_ops_type_date` | Daily limit count per operation | Medium (composite) |

---

## 6. QUERY CATALOG

### 6.1 File Queries

| **Query** | **SQL** | **Used By** | **Frequency** |
|---|---|---|---|
| Recent files (top 20) | `SELECT * FROM file_entries ORDER BY last_opened_at DESC LIMIT 20` | Home screen | Every home load |
| All files sorted | `SELECT * FROM file_entries ORDER BY {sort} {dir}` | File browser | On sort change |
| Search files | `SELECT * FROM file_entries WHERE name LIKE 'query%' ORDER BY name` | Search bar | Per keystroke (debounced) |
| Favorite files | `SELECT * FROM file_entries WHERE is_favorite = 1 ORDER BY name` | Favorites tab | On tab switch |
| File by path | `SELECT * FROM file_entries WHERE path = ?` | File open | Per file open |
| File count | `SELECT COUNT(*) FROM file_entries` | Stats display | On home load |
| Update last opened | `UPDATE file_entries SET last_opened_at = ? WHERE id = ?` | File open | Per file open |
| Toggle favorite | `UPDATE file_entries SET is_favorite = NOT is_favorite WHERE id = ?` | Favorite button | User action |

### 6.2 Bookmark Queries

| **Query** | **SQL** | **Used By** |
|---|---|---|
| Bookmarks for file | `SELECT * FROM bookmarks WHERE file_id = ? ORDER BY page_number` | Viewer bookmark panel |
| Add bookmark | `INSERT INTO bookmarks (file_id, page_number, label) VALUES (?, ?, ?)` | Bookmark button |
| Remove bookmark | `DELETE FROM bookmarks WHERE id = ?` | Swipe delete |
| Check page bookmarked | `SELECT COUNT(*) FROM bookmarks WHERE file_id = ? AND page_number = ?` | Bookmark icon state |

### 6.3 Annotation Queries

| **Query** | **SQL** | **Used By** |
|---|---|---|
| Annotations for page | `SELECT * FROM annotations WHERE file_id = ? AND page_number = ?` | Editor load |
| All annotations for file | `SELECT * FROM annotations WHERE file_id = ? ORDER BY page_number` | Flatten/export |
| Insert annotation | `INSERT INTO annotations (...) VALUES (...)` | Editor save |
| Update annotation | `UPDATE annotations SET json_data = ?, modified_at = ? WHERE id = ?` | Editor modify |
| Delete annotation | `DELETE FROM annotations WHERE id = ?` | Editor delete |
| Annotation count | `SELECT COUNT(*) FROM annotations WHERE file_id = ?` | File info display |

### 6.4 Operation History Queries

| **Query** | **SQL** | **Used By** |
|---|---|---|
| Today's count by type | `SELECT COUNT(*) FROM operation_history WHERE operation_type = ? AND performed_at >= ? AND performed_at < ?` | Premium gate (daily limit) |
| Recent operations | `SELECT * FROM operation_history ORDER BY performed_at DESC LIMIT 50` | History screen (future) |
| Log operation | `INSERT INTO operation_history (...) VALUES (...)` | After every tool use |
| Cleanup old history | `DELETE FROM operation_history WHERE performed_at < ?` | Monthly cleanup |

### 6.5 Recycle Bin Queries

| **Query** | **SQL** | **Used By** |
|---|---|---|
| All recycled items | `SELECT * FROM recycle_bin_entries ORDER BY deleted_at DESC` | Recycle bin screen |
| Expired items | `SELECT * FROM recycle_bin_entries WHERE expires_at < datetime('now')` | Auto-cleanup job |
| Restore item | `DELETE FROM recycle_bin_entries WHERE id = ?` (+ move file back) | Restore button |
| Empty entire bin | `DELETE FROM recycle_bin_entries` (+ delete all files) | Empty bin button |

---

## 7. DATA ACCESS OBJECTS (DAOs)

### 7.1 FileDao

```dart
@DriftAccessor(tables: [FileEntries])
class FileDao extends DatabaseAccessor<AppDatabase> with _$FileDaoMixin {
  FileDao(super.db);

  // ── Queries ──

  Future<List<FileEntry>> getRecentFiles({int limit = 20}) {
    return (select(fileEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
      ..limit(limit))
    .get();
  }

  Future<List<FileEntry>> getAllFiles({
    required String sortBy,
    required bool ascending,
  }) {
    return (select(fileEntries)
      ..orderBy([
        (t) => OrderingTerm(
          expression: switch (sortBy) {
            'name' => t.name,
            'size' => t.sizeBytes,
            'date' => t.modifiedAt,
            _ => t.lastOpenedAt,
          },
          mode: ascending ? OrderingMode.asc : OrderingMode.desc,
        ),
      ]))
    .get();
  }

  Future<List<FileEntry>> searchByName(String query) {
    return (select(fileEntries)
      ..where((t) => t.name.like('$query%'))
      ..orderBy([(t) => OrderingTerm.asc(t.name)])
      ..limit(50))
    .get();
  }

  Future<List<FileEntry>> getFavorites() {
    return (select(fileEntries)
      ..where((t) => t.isFavorite.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]))
    .get();
  }

  Stream<List<FileEntry>> watchRecentFiles({int limit = 20}) {
    return (select(fileEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
      ..limit(limit))
    .watch();
  }

  Future<FileEntry?> getByPath(String path) {
    return (select(fileEntries)..where((t) => t.path.equals(path)))
        .getSingleOrNull();
  }

  // ── Mutations ──

  Future<int> insertFile(FileEntriesCompanion entry) {
    return into(fileEntries).insert(entry, mode: InsertMode.insertOrReplace);
  }

  Future<void> updateLastOpened(int id) {
    return (update(fileEntries)..where((t) => t.id.equals(id)))
        .write(FileEntriesCompanion(lastOpenedAt: Value(DateTime.now())));
  }

  Future<void> toggleFavorite(int id) {
    return customStatement(
      'UPDATE file_entries SET is_favorite = NOT is_favorite WHERE id = ?',
      [id],
    );
  }

  Future<void> deleteFile(int id) {
    return (delete(fileEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<int> getFileCount() async {
    final count = fileEntries.id.count();
    final query = selectOnly(fileEntries)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count)!;
  }
}
```

### 7.2 BookmarkDao

```dart
@DriftAccessor(tables: [Bookmarks])
class BookmarkDao extends DatabaseAccessor<AppDatabase> with _$BookmarkDaoMixin {
  BookmarkDao(super.db);

  Future<List<Bookmark>> getForFile(int fileId) {
    return (select(bookmarks)
      ..where((t) => t.fileId.equals(fileId))
      ..orderBy([(t) => OrderingTerm.asc(t.pageNumber)]))
    .get();
  }

  Stream<List<Bookmark>> watchForFile(int fileId) {
    return (select(bookmarks)
      ..where((t) => t.fileId.equals(fileId))
      ..orderBy([(t) => OrderingTerm.asc(t.pageNumber)]))
    .watch();
  }

  Future<bool> isPageBookmarked(int fileId, int pageNumber) async {
    final count = bookmarks.id.count();
    final query = selectOnly(bookmarks)
      ..addColumns([count])
      ..where(bookmarks.fileId.equals(fileId) & bookmarks.pageNumber.equals(pageNumber));
    final result = await query.getSingle();
    return (result.read(count) ?? 0) > 0;
  }

  Future<int> add(int fileId, int pageNumber, {String label = ''}) {
    return into(bookmarks).insert(BookmarksCompanion.insert(
      fileId: fileId,
      pageNumber: pageNumber,
      label: label,
    ));
  }

  Future<void> remove(int id) {
    return (delete(bookmarks)..where((t) => t.id.equals(id))).go();
  }

  Future<void> removeAllForFile(int fileId) {
    return (delete(bookmarks)..where((t) => t.fileId.equals(fileId))).go();
  }
}
```

### 7.3 AnnotationDao

```dart
@DriftAccessor(tables: [Annotations])
class AnnotationDao extends DatabaseAccessor<AppDatabase> with _$AnnotationDaoMixin {
  AnnotationDao(super.db);

  Future<List<Annotation>> getForPage(int fileId, int pageNumber) {
    return (select(annotations)
      ..where((t) => t.fileId.equals(fileId) & t.pageNumber.equals(pageNumber))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
    .get();
  }

  Future<List<Annotation>> getAllForFile(int fileId) {
    return (select(annotations)
      ..where((t) => t.fileId.equals(fileId))
      ..orderBy([(t) => OrderingTerm.asc(t.pageNumber)]))
    .get();
  }

  Future<int> insert(AnnotationsCompanion annotation) {
    return into(annotations).insert(annotation);
  }

  Future<void> updateJsonData(int id, String jsonData) {
    return (update(annotations)..where((t) => t.id.equals(id)))
        .write(AnnotationsCompanion(
          jsonData: Value(jsonData),
          modifiedAt: Value(DateTime.now()),
        ));
  }

  Future<void> remove(int id) {
    return (delete(annotations)..where((t) => t.id.equals(id))).go();
  }

  Future<int> countForFile(int fileId) async {
    final count = annotations.id.count();
    final query = selectOnly(annotations)
      ..addColumns([count])
      ..where(annotations.fileId.equals(fileId));
    final result = await query.getSingle();
    return result.read(count)!;
  }
}
```

### 7.4 OperationHistoryDao

```dart
@DriftAccessor(tables: [OperationHistory])
class OperationHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$OperationHistoryDaoMixin {
  OperationHistoryDao(super.db);

  /// Count operations of a type performed today (for daily limit check)
  Future<int> getTodayCount(String operationType) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final count = operationHistory.id.count();
    final query = selectOnly(operationHistory)
      ..addColumns([count])
      ..where(
        operationHistory.operationType.equals(operationType) &
        operationHistory.performedAt.isBiggerOrEqualValue(startOfDay) &
        operationHistory.performedAt.isSmallerThanValue(endOfDay) &
        operationHistory.success.equals(true),
      );
    final result = await query.getSingle();
    return result.read(count)!;
  }

  Future<void> logOperation({
    required String type,
    int? fileId,
    String details = '{}',
    bool success = true,
    int durationMs = 0,
  }) {
    return into(operationHistory).insert(OperationHistoryCompanion.insert(
      operationType: type,
      fileId: Value(fileId),
      details: Value(details),
      success: Value(success),
      durationMs: Value(durationMs),
    ));
  }

  /// Cleanup entries older than 90 days
  Future<void> cleanupOld() {
    final cutoff = DateTime.now().subtract(const Duration(days: 90));
    return (delete(operationHistory)
      ..where((t) => t.performedAt.isSmallerThanValue(cutoff)))
    .go();
  }
}
```

---

## 8. MIGRATION STRATEGY

### 8.1 Version History

| **Version** | **Changes** | **Release** |
|---|---|---|
| v1 | Initial schema: files, bookmarks, annotations, signatures, recycle bin | MVP (v1.0.0) |
| v2 | Add `operation_history`, `premium_state` tables | v1.1.0 |
| v3 | Add `recent_searches`, add `thumbnailPath` to files | v1.2.0 |

### 8.2 Migration Code

```dart
Future<void> _migrateV1toV2(Migrator m) async {
  // Add operation_history table
  await m.createTable(operationHistory);
  
  // Add premium_state table
  await m.createTable(premiumState);
  
  // Insert default premium state
  await into(premiumState).insert(PremiumStateCompanion.insert());
}

Future<void> _migrateV2toV3(Migrator m) async {
  // Add recent_searches table
  await m.createTable(recentSearches);
  
  // Add thumbnailPath column to file_entries
  await m.addColumn(fileEntries, fileEntries.thumbnailPath);
  
  // Create index
  await m.createIndex(Index('idx_files_modified',
    'CREATE INDEX idx_files_modified ON file_entries (modified_at)'));
}
```

### 8.3 Migration Safety Rules

| **Rule** | **Implementation** |
|---|---|
| Never delete columns | Mark as deprecated, ignore in code |
| Never rename columns | Add new column, copy data, deprecate old |
| Always add `nullable` or `default` | New columns must not break existing rows |
| Wrap in foreign keys OFF/ON | Prevent constraint violations during migration |
| Test every migration path | v1→v3 (fresh), v1→v2→v3 (upgrade) |
| Backup before migration | Copy DB file before running migration |

---

## 9. SEED DATA & DEFAULTS

### 9.1 First-Run Initialization

```dart
Future<void> seedDefaults() async {
  // Premium: default to free tier
  final existing = await (select(premiumState)..limit(1)).getSingleOrNull();
  if (existing == null) {
    await into(premiumState).insert(PremiumStateCompanion.insert());
  }
}
```

### 9.2 Default Settings (Hive)

```dart
static final Map<String, dynamic> defaults = {
  SettingsBox.keyThemeMode: 'system',
  SettingsBox.keyLocaleCode: null,
  SettingsBox.keyDefaultView: 'list',
  SettingsBox.keySortBy: 'date',
  SettingsBox.keySortAscending: false,
  SettingsBox.keyDefaultZoom: 1.0,
  SettingsBox.keyScrollDirection: 'vertical',
  SettingsBox.keyReadingMode: 'day',
  SettingsBox.keyLastPenColor: 0xFFFF0000,
  SettingsBox.keyLastPenWidth: 2.0,
  SettingsBox.keyLastHighlightColor: 0xFFFFEB3B,
  SettingsBox.keyAppLockEnabled: false,
  SettingsBox.keyAutoLockTimeout: 60,
  SettingsBox.keyBiometricsEnabled: false,
  SettingsBox.keyScreenshotProtection: false,
  SettingsBox.keyOnboardingComplete: false,
  SettingsBox.keyLaunchCount: 0,
};
```

---

## 10. BACKUP & RECOVERY

### 10.1 Database Backup

```dart
class DatabaseBackupService {
  /// Create a backup of the database file
  Future<Result<String>> backup() async {
    try {
      final dbFile = File('${appSupportDir.path}/pdf_pro.db');
      final backupPath = '${appSupportDir.path}/pdf_pro_backup_'
          '${DateTime.now().millisecondsSinceEpoch}.db';
      
      await dbFile.copy(backupPath);
      return Result.success(backupPath);
    } catch (e) {
      return Result.failure(const DatabaseFailure());
    }
  }

  /// Restore database from backup
  Future<Result<void>> restore(String backupPath) async {
    try {
      final dbFile = File('${appSupportDir.path}/pdf_pro.db');
      final backup = File(backupPath);
      
      if (!await backup.exists()) {
        return Result.failure(const FileNotFoundFailure());
      }
      
      // Close current database connection
      await AppDatabase.instance.close();
      
      // Replace with backup
      await backup.copy(dbFile.path);
      
      // Reopen
      AppDatabase.reinitialize();
      
      return const Result.success(null);
    } catch (e) {
      return Result.failure(const DatabaseFailure());
    }
  }
}
```

### 10.2 Export User Data (GDPR)

```dart
Future<Result<String>> exportUserData() async {
  final data = {
    'exported_at': DateTime.now().toIso8601String(),
    'bookmarks': await db.bookmarkDao.getAll().then((b) => b.map((e) => e.toJson()).toList()),
    'annotations_count': await db.annotationDao.getTotalCount(),
    'favorites': await db.fileDao.getFavorites().then((f) => f.map((e) => {
      'name': e.name, 'path': e.path, 'favorited': true,
    }).toList()),
    'settings': HiveService.exportAll(),
  };
  
  final json = jsonEncode(data);
  final exportPath = '${(await getExternalStorageDirectory())!.path}/pdf_pro_export.json';
  await File(exportPath).writeAsString(json);
  
  return Result.success(exportPath);
}
```

---

## 11. PERFORMANCE CONSIDERATIONS

### 11.1 Query Performance Targets

| **Query** | **Target** | **Optimization** |
|---|---|---|
| Recent 20 files | < 30ms | Index on `last_opened_at` |
| Search (LIKE prefix) | < 80ms | Index on `name` + prefix LIKE |
| Annotations for page | < 10ms | Composite index `(file_id, page_number)` |
| Daily op count | < 20ms | Composite index `(type, performed_at)` |
| File count | < 5ms | SQLite `COUNT(*)` is fast |

### 11.2 WAL Mode Benefits

| **Benefit** | **Impact** |
|---|---|
| Readers don't block writers | Annotations save while viewer reads |
| Writers don't block readers | File list updates while user scrolls |
| Crash recovery | WAL auto-checkpoints, no data loss |
| Better concurrency | Multiple DAOs can operate simultaneously |

---

## 12. SCHEMA WORKFLOW DIAGRAMS

### 12.1 File Lifecycle

```mermaid
graph TD
    IMPORT["File imported /<br/>scanned / created"] --> INSERT["INSERT into<br/>file_entries"]
    INSERT --> INDEX["Generate thumbnail<br/>+ page count"]
    INDEX --> STORED["✅ File tracked"]
    
    STORED --> OPEN["User opens file"]
    OPEN --> UPDATE_OPENED["UPDATE last_opened_at"]
    
    STORED --> EDIT["User edits"]
    EDIT --> UPDATE_MODIFIED["UPDATE modified_at"]
    
    STORED --> DELETE["User deletes"]
    DELETE --> RECYCLE["INSERT into<br/>recycle_bin_entries"]
    RECYCLE --> TIMER["30-day timer"]
    TIMER -->|Expired| PERMANENT["DELETE file +<br/>DELETE recycle entry +<br/>CASCADE bookmarks,<br/>annotations"]
    TIMER -->|User restores| RESTORE["DELETE recycle entry<br/>File still in file_entries"]
    
    style STORED fill:#C8E6C9,stroke:#2E7D32
    style PERMANENT fill:#FFCDD2,stroke:#B71C1C
```

### 12.2 Annotation Save Flow

```mermaid
graph TD
    DRAW["User draws<br/>annotation"] --> BUILD["Build JSON<br/>data object"]
    BUILD --> CHECK{"Annotation<br/>exists?"}
    
    CHECK -->|New| INSERT["INSERT annotation<br/>with json_data"]
    CHECK -->|Existing| UPDATE["UPDATE json_data<br/>+ modified_at"]
    
    INSERT & UPDATE --> AUTO_SAVE{"Auto-save<br/>timer (30s)?"}
    AUTO_SAVE -->|Yes| FLUSH["Flush to PDF<br/>via Syncfusion"]
    AUTO_SAVE -->|No| WAIT["Wait for timer<br/>or manual save"]
    
    FLUSH --> ATOMIC["Atomic file save<br/>(tmp → rename)"]
    ATOMIC --> SUCCESS["✅ Annotations<br/>persisted in DB + PDF"]
    
    style SUCCESS fill:#C8E6C9,stroke:#2E7D32
```

### 12.3 Premium Gate Check

```mermaid
graph TD
    TOOL["User taps<br/>tool (e.g. Merge)"] --> CACHE{"Hive cache:<br/>isPremium?"}
    
    CACHE -->|Yes| ALLOW["✅ Allow operation"]
    CACHE -->|No| DB_CHECK["Query<br/>premium_state table"]
    
    DB_CHECK --> ACTIVE{"isActive AND<br/>expiresAt > now?"}
    ACTIVE -->|Yes| UPDATE_CACHE["Update Hive cache<br/>isPremium = true"] --> ALLOW
    
    ACTIVE -->|No| LIMIT["Query<br/>operation_history"]
    LIMIT --> COUNT{"Today's count<br/>< free limit?"}
    
    COUNT -->|Yes| ALLOW
    COUNT -->|No| GATE["Show premium<br/>gate / watch ad"]
    
    GATE --> AD{"Watch ad?"}
    AD -->|Yes| REWARD["+1 operation<br/>for today"] --> ALLOW
    AD -->|No| UPGRADE["Show premium<br/>subscription options"]
    
    ALLOW --> LOG["INSERT into<br/>operation_history"]
    
    style ALLOW fill:#C8E6C9,stroke:#2E7D32
    style GATE fill:#FFF9C4,stroke:#F57F17
```

### 12.4 Migration Decision Tree

```mermaid
graph TD
    LAUNCH["App Launch"] --> READ_VER["Read current<br/>schemaVersion"]
    READ_VER --> COMPARE{"DB version<br/>== current?"}
    
    COMPARE -->|Equal| OPEN["Open DB normally"]
    COMPARE -->|DB older| BACKUP["Backup DB file"]
    COMPARE -->|DB newer| ERROR["❌ Downgrade<br/>not supported"]
    
    BACKUP --> FK_OFF["PRAGMA<br/>foreign_keys OFF"]
    FK_OFF --> MIGRATE["Run migrations<br/>sequentially"]
    MIGRATE --> FK_ON["PRAGMA<br/>foreign_keys ON"]
    FK_ON --> VERIFY["Verify schema<br/>integrity"]
    VERIFY --> OPEN
    
    OPEN --> SEED["Run seed<br/>defaults"]
    SEED --> READY["✅ Database ready"]
    
    ERROR --> RESET["Offer factory<br/>reset option"]
    
    style READY fill:#C8E6C9,stroke:#2E7D32
    style ERROR fill:#FFCDD2,stroke:#B71C1C
```
