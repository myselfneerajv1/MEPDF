/// Analytics entries: local-only event tracking.
///
/// Reference: ANALYTICS_EVENTS.md §4.2
import 'package:drift/drift.dart';

class AnalyticsEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventName => text().withLength(max: 60)();
  TextColumn get properties => text().withDefault(const Constant('{}'))();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
  TextColumn get sessionId => text().nullable()();
}
