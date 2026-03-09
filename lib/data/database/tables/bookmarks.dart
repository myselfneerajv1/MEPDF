/// Bookmarks table: page-level bookmarks within PDFs.
///
/// Reference: DATABASE_SCHEMA.md §2.2
import 'package:drift/drift.dart';

import 'file_entries.dart';

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fileId => integer().references(FileEntries, #id)();
  IntColumn get pageNumber => integer()();
  TextColumn get label => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {fileId, pageNumber}, // One bookmark per page per file
      ];
}
