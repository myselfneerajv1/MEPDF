/// Recycle Bin DAO: soft-delete, restore, auto-purge operations.
///
/// Reference: TAD §data-layer, DATABASE_SCHEMA §recycle_bin
library;

import 'package:drift/drift.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/data/database/tables/recycle_bin_entries.dart';
import 'package:pdf_pro_editor/data/database/tables/file_entries.dart';

part 'recycle_bin_dao.g.dart';

@DriftAccessor(tables: [RecycleBinEntries, FileEntries])
class RecycleBinDao extends DatabaseAccessor<AppDatabase>
    with _$RecycleBinDaoMixin {
  RecycleBinDao(super.db);

  /// Get all items in recycle bin, newest first
  Future<List<RecycleBinEntry>> getAllItems() {
    return (select(recycleBinEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .get();
  }

  /// Watch recycle bin items (live stream)
  Stream<List<RecycleBinEntry>> watchAllItems() {
    return (select(recycleBinEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .watch();
  }

  /// Move a file to the recycle bin
  Future<void> moveToRecycleBin({
    required int fileId,
    required String originalPath,
    required String fileName,
    required int sizeBytes,
  }) async {
    await into(recycleBinEntries).insert(
      RecycleBinEntriesCompanion.insert(
        originalPath: originalPath,
        name: fileName,
      ),
    );
    // Remove from file entries
    await (delete(fileEntries)..where((f) => f.id.equals(fileId))).go();
  }

  /// Restore a file from recycle bin back to file entries
  Future<void> restoreItem(int recycleBinId) async {
    final item = await (select(recycleBinEntries)
          ..where((t) => t.id.equals(recycleBinId)))
        .getSingle();

    // Re-add to file entries
    await into(fileEntries).insert(
      FileEntriesCompanion.insert(
        path: item.originalPath,
        name: item.name,
        sizeBytes: Value(item.sizeBytes),
        modifiedAt: Value(DateTime.now()),
      ),
    );

    // Remove from recycle bin
    await (delete(recycleBinEntries)..where((t) => t.id.equals(recycleBinId)))
        .go();
  }

  /// Permanently delete an item
  Future<void> permanentlyDelete(int recycleBinId) {
    return (delete(recycleBinEntries)..where((t) => t.id.equals(recycleBinId)))
        .go();
  }

  /// Empty entire recycle bin
  Future<void> emptyAll() {
    return delete(recycleBinEntries).go();
  }

  /// Auto-purge items older than [days]
  Future<int> purgeOlderThan(int days) async {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return (delete(recycleBinEntries)
          ..where((t) => t.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// Get count of items in recycle bin
  Future<int> getItemCount() async {
    final count = recycleBinEntries.id.count();
    final query = selectOnly(recycleBinEntries)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
