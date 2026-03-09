/// Base class for all PDF tool operations.
///
/// Provides common pattern: validate → execute → log result.
/// Reference: TAD §domain-layer, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'package:pdf_pro_editor/core/error/failures.dart';
import 'package:pdf_pro_editor/core/error/result.dart';
import 'package:pdf_pro_editor/core/utils/app_logger.dart';
import 'package:pdf_pro_editor/data/database/daos/operation_history_dao.dart';

/// Result of a tool operation
class ToolResult {
  final String outputPath;
  final int outputSizeBytes;
  final int durationMs;

  ToolResult({
    required this.outputPath,
    required this.outputSizeBytes,
    required this.durationMs,
  });
}

/// Base service with logging and limit checking
abstract class BaseToolService {
  final OperationHistoryDao _historyDao;

  BaseToolService(this._historyDao);

  /// The operation type name (for limits + history)
  String get operationType;

  /// Execute and log the operation
  Future<Result<ToolResult>> executeAndLog(
    Future<ToolResult> Function() operation, {
    String? inputInfo,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      final result = await operation();
      stopwatch.stop();

      await _historyDao.logOperation(
        type: operationType,
        success: true,
        durationMs: stopwatch.elapsedMilliseconds,
        inputInfo: inputInfo,
        outputInfo:
            '${(result.outputSizeBytes / 1024 / 1024).toStringAsFixed(1)} MB',
      );

      AppLogger.info(
          '$operationType completed in ${stopwatch.elapsedMilliseconds}ms');
      return Result.success(result);
    } catch (e, st) {
      stopwatch.stop();
      AppLogger.error('$operationType failed', e, st);

      await _historyDao.logOperation(
        type: operationType,
        success: false,
        durationMs: stopwatch.elapsedMilliseconds,
        inputInfo: inputInfo,
      );

      return Result.failure(ToolFailure(operationType, e.toString()));
    }
  }

  /// Check if the daily free limit is reached
  Future<bool> isDailyLimitReached(int limit) async {
    final count = await _historyDao.getTodayCount(operationType);
    return count >= limit;
  }

  /// Get remaining uses today
  Future<int> getRemainingUses(int limit) async {
    final count = await _historyDao.getTodayCount(operationType);
    return (limit - count).clamp(0, limit);
  }
}
