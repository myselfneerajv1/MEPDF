/// Concrete AppFailure subclasses for every error category.
///
/// Each failure has a unique code, descriptive message, and
/// recoverability flag. Grouped by layer/domain.
///
/// Reference: error_handling.md §3.2-3.6
library;

import 'result.dart';

// ============================================================
// FILE SYSTEM FAILURES
// ============================================================

class FileNotFoundFailure extends AppFailure {
  final String? path;
  const FileNotFoundFailure({this.path});

  @override
  String get code => 'FILE_NOT_FOUND';
  @override
  String get message => 'File not found${path != null ? ': $path' : ''}';
}

class StorageFullFailure extends AppFailure {
  final int? availableMb;
  const StorageFullFailure({this.availableMb});

  @override
  String get code => 'STORAGE_FULL';
  @override
  String get message => 'Not enough storage space';
}

class PermissionDeniedFailure extends AppFailure {
  final String permissionType;
  const PermissionDeniedFailure({this.permissionType = 'storage'});

  @override
  String get code => 'PERMISSION_DENIED';
  @override
  String get message => 'Permission denied: $permissionType';
  @override
  bool get isRecoverable => true;
}

// ============================================================
// PDF FAILURES
// ============================================================

class PdfCorruptedFailure extends AppFailure {
  const PdfCorruptedFailure();

  @override
  String get code => 'PDF_CORRUPTED';
  @override
  String get message => 'This PDF file is corrupted or invalid';
  @override
  bool get isRecoverable => false;
}

class PdfPasswordRequiredFailure extends AppFailure {
  const PdfPasswordRequiredFailure();

  @override
  String get code => 'PDF_PASSWORD_REQUIRED';
  @override
  String get message => 'This PDF is password protected';
  @override
  bool get isRecoverable => true;
}

class PdfPasswordWrongFailure extends AppFailure {
  final int attempts;
  const PdfPasswordWrongFailure({this.attempts = 0});

  @override
  String get code => 'PDF_PASSWORD_WRONG';
  @override
  String get message => 'Incorrect password';
  @override
  bool get isRecoverable => true;
}

class PdfTooLargeFailure extends AppFailure {
  final int sizeMb;
  const PdfTooLargeFailure({this.sizeMb = 0});

  @override
  String get code => 'PDF_TOO_LARGE';
  @override
  String get message => 'PDF is too large (${sizeMb}MB)';
  @override
  bool get isRecoverable => false;
}

// ============================================================
// TOOL OPERATION FAILURES
// ============================================================

class ToolOperationFailure extends AppFailure {
  final String toolName;
  final String reason;
  const ToolOperationFailure({
    required this.toolName,
    required this.reason,
  });

  @override
  String get code => 'TOOL_${toolName.toUpperCase()}_FAILED';
  @override
  String get message => '$toolName failed: $reason';
}

/// Convenience alias for tool failures
class ToolFailure extends ToolOperationFailure {
  const ToolFailure(String tool, String reason)
      : super(toolName: tool, reason: reason);
}

/// Validation failure for tool input checks
class ValidationFailure extends ToolOperationFailure {
  const ValidationFailure(String tool, String reason)
      : super(toolName: tool, reason: reason);

  @override
  String get code => 'VALIDATION_${toolName.toUpperCase()}';
}

class ToolTimeoutFailure extends AppFailure {
  final String toolName;
  final int durationMs;
  const ToolTimeoutFailure({required this.toolName, required this.durationMs});

  @override
  String get code => 'TOOL_TIMEOUT';
  @override
  String get message => '$toolName timed out after ${durationMs ~/ 1000}s';
  @override
  bool get isRecoverable => true;
}

// ============================================================
// DATABASE FAILURES
// ============================================================

class DatabaseFailure extends AppFailure {
  final String reason;
  const DatabaseFailure({this.reason = 'Database operation failed'});

  @override
  String get code => 'DATABASE_ERROR';
  @override
  String get message => reason;
}

class MigrationFailure extends AppFailure {
  final String reason;
  const MigrationFailure({this.reason = 'Migration failed'});

  @override
  String get code => 'MIGRATION_ERROR';
  @override
  String get message => reason;
  @override
  bool get isRecoverable => false;
}

// ============================================================
// PREMIUM / BILLING FAILURES
// ============================================================

class DailyLimitReachedFailure extends AppFailure {
  final String operation;
  final int limit;
  const DailyLimitReachedFailure({
    required this.operation,
    required this.limit,
  });

  @override
  String get code => 'DAILY_LIMIT_REACHED';
  @override
  String get message => 'Daily limit of $limit reached for $operation';
  @override
  bool get isRecoverable => true;
}

class PurchaseFailure extends AppFailure {
  final String reason;
  const PurchaseFailure({this.reason = 'Purchase failed'});

  @override
  String get code => 'PURCHASE_FAILED';
  @override
  String get message => reason;
  @override
  bool get isRecoverable => true;
}

// ============================================================
// GENERIC FAILURES
// ============================================================

class UnknownFailure extends AppFailure {
  final String? errorMessage;
  const UnknownFailure({this.errorMessage});

  @override
  String get code => 'UNKNOWN';
  @override
  String get message => errorMessage ?? 'An unexpected error occurred';
}

class OutOfMemoryFailure extends AppFailure {
  const OutOfMemoryFailure();

  @override
  String get code => 'OUT_OF_MEMORY';
  @override
  String get message => 'Not enough memory to complete this operation';
  @override
  bool get isRecoverable => false;
}
