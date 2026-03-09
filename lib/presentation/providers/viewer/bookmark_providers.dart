/// Bookmark providers for the viewer.
///
/// Uses BookmarkDao streams for live updates.
/// Reference: STATE_MANAGEMENT.md §4.3
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';

/// Watch all bookmarks for a file (live stream)
final bookmarksForFileProvider = StreamProvider.family<List<Bookmark>, int>(
  (ref, fileId) {
    final dao = ref.watch(bookmarkDaoProvider);
    return dao.watchForFile(fileId);
  },
);

/// Check if current page is bookmarked
final isPageBookmarkedProvider =
    FutureProvider.family<bool, ({int fileId, int page})>(
  (ref, args) async {
    final dao = ref.watch(bookmarkDaoProvider);
    return dao.isPageBookmarked(args.fileId, args.page);
  },
);
