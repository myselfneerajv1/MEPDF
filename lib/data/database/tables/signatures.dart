/// Signatures table: saved user signatures for reuse.
///
/// Reference: DATABASE_SCHEMA.md §2.4
import 'package:drift/drift.dart';

class Signatures extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withDefault(const Constant('Signature'))();
  TextColumn get imagePath => text()(); // Path to saved signature image
  TextColumn get type => text()(); // drawn, typed, uploaded
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
