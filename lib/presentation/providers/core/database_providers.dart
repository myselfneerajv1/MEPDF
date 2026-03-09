/// Riverpod providers for database and services.
///
/// These are the root providers that the rest of the app depends on.
/// Reference: STATE_MANAGEMENT.md §3
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/data/database/daos/file_dao.dart';
import 'package:pdf_pro_editor/data/database/daos/bookmark_dao.dart';
import 'package:pdf_pro_editor/data/database/daos/operation_history_dao.dart';
import 'package:pdf_pro_editor/data/database/daos/recycle_bin_dao.dart';
import 'package:pdf_pro_editor/data/services/file_scanner_service.dart';
import 'package:pdf_pro_editor/data/services/settings_service.dart';

// ════════════════════════════════════════════
// DATABASE PROVIDERS
// ════════════════════════════════════════════

/// The singleton database instance
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

/// File DAO
final fileDaoProvider = Provider<FileDao>((ref) {
  return ref.watch(databaseProvider).fileDao;
});

/// Bookmark DAO
final bookmarkDaoProvider = Provider<BookmarkDao>((ref) {
  return ref.watch(databaseProvider).bookmarkDao;
});

/// Operation history DAO
final operationHistoryDaoProvider = Provider<OperationHistoryDao>((ref) {
  return ref.watch(databaseProvider).operationHistoryDao;
});

/// Recycle bin DAO
final recycleBinDaoProvider = Provider<RecycleBinDao>((ref) {
  return ref.watch(databaseProvider).recycleBinDao;
});

// ════════════════════════════════════════════
// SERVICE PROVIDERS
// ════════════════════════════════════════════

/// File scanner service
final fileScannerProvider = Provider<FileScannerService>((ref) {
  return FileScannerService(ref.watch(fileDaoProvider));
});

/// Settings service (Hive-based)
final settingsProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});
