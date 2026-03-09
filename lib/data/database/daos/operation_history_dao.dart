/// OperationHistoryDao: tracks tool usage for daily limits.
///
/// Reference: DATABASE_SCHEMA.md §7.3
import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/operation_history.dart';

part 'operation_history_dao.g.dart';

@DriftAccessor(tables: [OperationHistory])
class OperationHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$OperationHistoryDaoMixin {
  OperationHistoryDao(super.db);

  /// Count today's operations of a specific type (for daily limits)
  Future<int> getTodayCount(String operationType) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final count = operationHistory.id.count();
    final query = selectOnly(operationHistory)
      ..addColumns([count])
      ..where(operationHistory.operationType.equals(operationType) &
          operationHistory.performedAt.isBiggerOrEqualValue(startOfDay));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Log a completed operation
  Future<int> logOperation({
    required String type,
    required bool success,
    int? durationMs,
    String? inputInfo,
    String? outputInfo,
  }) {
    return into(operationHistory).insert(
      OperationHistoryCompanion.insert(
        operationType: type,
        success: Value(success),
        durationMs: Value(durationMs),
        inputInfo: Value(inputInfo),
        outputInfo: Value(outputInfo),
      ),
    );
  }

  /// Get recent operations (for history screen)
  Future<List<OperationHistoryData>> getRecent({int limit = 50}) {
    return (select(operationHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.performedAt)])
          ..limit(limit))
        .get();
  }

  /// Delete operations older than N days
  Future<int> deleteOlderThan(DateTime cutoff) {
    return (delete(operationHistory)
          ..where((t) => t.performedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}
