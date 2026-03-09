/// File entries table: stores metadata for every PDF discovered on device.
///
/// Reference: DATABASE_SCHEMA.md §2.1
import 'package:drift/drift.dart';

class FileEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  TextColumn get name => text()();
  TextColumn get extension => text().withDefault(const Constant('pdf'))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get pageCount => integer().nullable()();
  BoolColumn get isEncrypted => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get thumbnailPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get modifiedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  IntColumn get viewCount => integer().withDefault(const Constant(0))();
}
