/// BookmarkDao: queries for page-level bookmarks.
///
/// Reference: DATABASE_SCHEMA.md §7.2
import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/bookmarks.dart';
import '../tables/file_entries.dart';

part 'bookmark_dao.g.dart';

@DriftAccessor(tables: [Bookmarks, FileEntries])
class BookmarkDao extends DatabaseAccessor<AppDatabase>
    with _$BookmarkDaoMixin {
  BookmarkDao(super.db);

  /// Get all bookmarks for a file
  Future<List<Bookmark>> getForFile(int fileId) {
    return (select(bookmarks)
          ..where((t) => t.fileId.equals(fileId))
          ..orderBy([(t) => OrderingTerm.asc(t.pageNumber)]))
        .get();
  }

  /// Check if a specific page is bookmarked
  Future<bool> isPageBookmarked(int fileId, int pageNumber) async {
    final result = await (select(bookmarks)
          ..where(
              (t) => t.fileId.equals(fileId) & t.pageNumber.equals(pageNumber)))
        .getSingleOrNull();
    return result != null;
  }

  /// Add a bookmark
  Future<int> addBookmark(int fileId, int pageNumber, {String? label}) {
    return into(bookmarks).insert(
      BookmarksCompanion.insert(
        fileId: fileId,
        pageNumber: pageNumber,
        label: Value(label),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Remove a bookmark
  Future<int> removeBookmark(int fileId, int pageNumber) {
    return (delete(bookmarks)
          ..where(
              (t) => t.fileId.equals(fileId) & t.pageNumber.equals(pageNumber)))
        .go();
  }

  /// Remove all bookmarks for a file
  Future<int> removeAllForFile(int fileId) {
    return (delete(bookmarks)..where((t) => t.fileId.equals(fileId))).go();
  }

  /// Watch bookmarks for a file (live)
  Stream<List<Bookmark>> watchForFile(int fileId) {
    return (select(bookmarks)
          ..where((t) => t.fileId.equals(fileId))
          ..orderBy([(t) => OrderingTerm.asc(t.pageNumber)]))
        .watch();
  }

  /// Count bookmarks for a file
  Future<int> countForFile(int fileId) async {
    final count = bookmarks.id.count();
    final query = selectOnly(bookmarks)
      ..addColumns([count])
      ..where(bookmarks.fileId.equals(fileId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
