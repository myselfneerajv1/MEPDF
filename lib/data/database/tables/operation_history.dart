/// Operation history: tracks tool usage for daily limits and analytics.
///
/// Reference: DATABASE_SCHEMA.md §2.7
import 'package:drift/drift.dart';

class OperationHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operationType => text()(); // merge, split, compress, etc.
  BoolColumn get success => boolean().withDefault(const Constant(true))();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get inputInfo =>
      text().nullable()(); // e.g., "3 files, 15MB total"
  TextColumn get outputInfo => text().nullable()(); // e.g., "1 file, 5MB"
  DateTimeColumn get performedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
