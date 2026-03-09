/// PDF Viewer provider: manages viewer state, page tracking, and reading modes.
///
/// Reference: STATE_MANAGEMENT.md §4.3, §6.1
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';

// ════════════════════════════════════════════
// READING MODE
// ════════════════════════════════════════════

enum ReadingMode { day, night, sepia }

final readingModeProvider =
    StateProvider<ReadingMode>((ref) => ReadingMode.day);

// ════════════════════════════════════════════
// CURRENT PAGE TRACKING
// ════════════════════════════════════════════

/// Tracks current page per file path
final currentPageProvider = StateProvider.family<int, String>(
  (ref, filePath) => 0,
);

// ════════════════════════════════════════════
// VIEWER PANEL STATE
// ════════════════════════════════════════════

enum ViewerPanel { none, bookmarks, search, thumbnails }

final viewerPanelProvider = StateProvider<ViewerPanel>(
  (ref) => ViewerPanel.none,
);

// ════════════════════════════════════════════
// FILE ENTRY FOR VIEWER
// ════════════════════════════════════════════

/// Get the file entry for a given path (so we have the DB id)
final fileEntryProvider = FutureProvider.family<FileEntry?, String>(
  (ref, filePath) async {
    final dao = ref.watch(fileDaoProvider);
    return dao.getFileByPath(filePath);
  },
);

/// Mark file as opened (updates lastOpenedAt + viewCount)
final markFileOpenedProvider = FutureProvider.family<void, String>(
  (ref, filePath) async {
    final dao = ref.watch(fileDaoProvider);
    final entry = await dao.getFileByPath(filePath);
    if (entry != null) {
      await dao.markAsOpenedRaw(entry.id);
    }
  },
);
