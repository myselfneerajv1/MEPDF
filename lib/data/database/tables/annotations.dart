/// Annotations table: stores all annotation data (highlights, drawings, text, shapes).
///
/// The `data` column holds JSON with type-specific properties.
/// Reference: DATABASE_SCHEMA.md §2.3
import 'package:drift/drift.dart';

import 'file_entries.dart';

class Annotations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fileId => integer().references(FileEntries, #id)();
  IntColumn get pageNumber => integer()();
  TextColumn get type =>
      text()(); // highlight, freehand, text_note, image, shape, signature
  TextColumn get data => text()(); // JSON blob with type-specific properties
  IntColumn get color => integer().nullable()(); // ARGB int
  RealColumn get opacity => real().withDefault(const Constant(1.0))();
  RealColumn get strokeWidth => real().withDefault(const Constant(2.0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get modifiedAt => dateTime().withDefault(currentDateAndTime)();
}
