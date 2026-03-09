/// FileDao: all queries related to PDF file entries.
///
/// Reference: DATABASE_SCHEMA.md §7.1
import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/file_entries.dart';

part 'file_dao.g.dart';

@DriftAccessor(tables: [FileEntries])
class FileDao extends DatabaseAccessor<AppDatabase> with _$FileDaoMixin {
  FileDao(super.db);

  /// Get all files sorted by a column
  Future<List<FileEntry>> getAllFiles({
    required String sortBy,
    bool ascending = true,
  }) {
    final query = select(fileEntries);
    final order = ascending ? OrderingMode.asc : OrderingMode.desc;

    switch (sortBy) {
      case 'name':
        query.orderBy([(t) => OrderingTerm(expression: t.name, mode: order)]);
      case 'date':
        query.orderBy(
            [(t) => OrderingTerm(expression: t.modifiedAt, mode: order)]);
      case 'size':
        query.orderBy(
            [(t) => OrderingTerm(expression: t.sizeBytes, mode: order)]);
      default:
        query.orderBy([(t) => OrderingTerm(expression: t.name, mode: order)]);
    }

    return query.get();
  }

  /// Get recently opened files (limit 20)
  Future<List<FileEntry>> getRecentFiles({int limit = 20}) {
    final query = select(fileEntries)
      ..where((t) => t.lastOpenedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
      ..limit(limit);
    return query.get();
  }

  /// Get favorite files
  Future<List<FileEntry>> getFavorites() {
    final query = select(fileEntries)
      ..where((t) => t.isFavorite.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.get();
  }

  /// Search files by name
  Future<List<FileEntry>> searchFiles(String query) {
    return (select(fileEntries)
          ..where((t) => t.name.like('%$query%'))
          ..orderBy([(t) => OrderingTerm.asc(t.name)])
          ..limit(50))
        .get();
  }

  /// Get single file by path
  Future<FileEntry?> getFileByPath(String path) {
    return (select(fileEntries)..where((t) => t.path.equals(path)))
        .getSingleOrNull();
  }

  /// Insert or update a file entry
  Future<int> upsertFile(FileEntriesCompanion entry) {
    return into(fileEntries).insertOnConflictUpdate(entry);
  }

  /// Update last opened timestamp and increment view count
  Future<void> markAsOpened(int fileId) {
    return (update(fileEntries)..where((t) => t.id.equals(fileId))).write(
      FileEntriesCompanion(
        lastOpenedAt: Value(DateTime.now()),
        viewCount: const Value.ofNullable(null), // Will be set by raw SQL
      ),
    );
  }

  /// Update last opened with view count increment via raw SQL
  Future<void> markAsOpenedRaw(int fileId) async {
    await customStatement(
      'UPDATE file_entries SET last_opened_at = ?, view_count = view_count + 1 WHERE id = ?',
      [DateTime.now().millisecondsSinceEpoch, fileId],
    );
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(int fileId, bool isFavorite) {
    return (update(fileEntries)..where((t) => t.id.equals(fileId))).write(
      FileEntriesCompanion(isFavorite: Value(isFavorite)),
    );
  }

  /// Delete a file entry
  Future<int> deleteFile(int fileId) {
    return (delete(fileEntries)..where((t) => t.id.equals(fileId))).go();
  }

  /// Watch all files (Stream for real-time UI updates)
  Stream<List<FileEntry>> watchAllFiles() {
    return (select(fileEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.modifiedAt)]))
        .watch();
  }

  /// Watch recent files
  Stream<List<FileEntry>> watchRecentFiles({int limit = 20}) {
    return (select(fileEntries)
          ..where((t) => t.lastOpenedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
          ..limit(limit))
        .watch();
  }

  /// Count total files
  Future<int> countFiles() async {
    final count = fileEntries.id.count();
    final query = selectOnly(fileEntries)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
