/// Recycle bin: soft-deleted files for recovery.
///
/// Reference: DATABASE_SCHEMA.md §2.5
import 'package:drift/drift.dart';

class RecycleBinEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get originalPath => text()();
  TextColumn get name => text()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().withDefault(currentDateAndTime)();
  // Auto-purge entries older than 30 days
}
