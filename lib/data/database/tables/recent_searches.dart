/// Recent searches: history of in-PDF text searches.
///
/// Reference: DATABASE_SCHEMA.md §2.6
import 'package:drift/drift.dart';

class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get query => text()();
  IntColumn get resultCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get searchedAt => dateTime().withDefault(currentDateAndTime)();
}
