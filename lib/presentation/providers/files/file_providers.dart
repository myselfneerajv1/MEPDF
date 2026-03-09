/// File browser providers: manages file listing, sorting, and search.
///
/// Uses Drift's Stream-based watchers for live updates.
/// Reference: STATE_MANAGEMENT.md §4.2
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';

// ════════════════════════════════════════════
// SORT STATE
// ════════════════════════════════════════════

enum FileSortMode { name, date, size }

final fileSortProvider =
    StateProvider<FileSortMode>((ref) => FileSortMode.date);

// ════════════════════════════════════════════
// FILE LIST PROVIDERS
// ════════════════════════════════════════════

/// All files, sorted according to current sort mode
final allFilesProvider = FutureProvider<List<FileEntry>>((ref) async {
  final dao = ref.watch(fileDaoProvider);
  final sort = ref.watch(fileSortProvider);

  return dao.getAllFiles(
    sortBy: switch (sort) {
      FileSortMode.name => 'name',
      FileSortMode.date => 'date',
      FileSortMode.size => 'size',
    },
    ascending: sort == FileSortMode.name,
  );
});

/// Recent files (last 20 opened)
final recentFilesProvider = FutureProvider<List<FileEntry>>((ref) async {
  final dao = ref.watch(fileDaoProvider);
  return dao.getRecentFiles();
});

/// Stream-based watcher for real-time file list updates
final filesStreamProvider = StreamProvider<List<FileEntry>>((ref) {
  final dao = ref.watch(fileDaoProvider);
  return dao.watchAllFiles();
});

/// Recent files stream
final recentFilesStreamProvider = StreamProvider<List<FileEntry>>((ref) {
  final dao = ref.watch(fileDaoProvider);
  return dao.watchRecentFiles();
});

// ════════════════════════════════════════════
// SEARCH
// ════════════════════════════════════════════

final fileSearchQueryProvider = StateProvider<String>((ref) => '');

final fileSearchResultsProvider = FutureProvider<List<FileEntry>>((ref) async {
  final query = ref.watch(fileSearchQueryProvider);
  if (query.length < 2) return [];

  final dao = ref.watch(fileDaoProvider);
  return dao.searchFiles(query);
});

// ════════════════════════════════════════════
// SCAN
// ════════════════════════════════════════════

/// Trigger device scan and return count
final fileScanProvider = FutureProvider.autoDispose<int>((ref) async {
  final scanner = ref.watch(fileScannerProvider);
  final count = await scanner.scanDevice();
  ref.invalidate(allFilesProvider);
  ref.invalidate(recentFilesProvider);
  return count;
});
