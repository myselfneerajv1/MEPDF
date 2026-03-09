/// Bookmarks panel: shows saved bookmarks for a file, tap to navigate.
///
/// Reference: UI/UX §viewer
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/viewer/bookmark_providers.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';

class BookmarksPanel extends ConsumerWidget {
  final int fileId;
  final void Function(int page) onPageTap;

  const BookmarksPanel({
    super.key,
    required this.fileId,
    required this.onPageTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksForFileProvider(fileId));

    return Material(
      elevation: 8,
      color: context.colorScheme.surface,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: context.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.bookmark, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Bookmarks', style: context.textTheme.titleMedium),
              ],
            ),
          ),

          // Bookmark list
          Expanded(
            child: bookmarks.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bookmark_outline,
                            size: 48, color: context.colorScheme.outline),
                        const SizedBox(height: 8),
                        Text('No bookmarks yet',
                            style: context.textTheme.bodyMedium
                                ?.copyWith(color: context.colorScheme.outline)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final bookmark = list[index];
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: context.colorScheme.primaryContainer,
                        child: Text(
                          '${bookmark.pageNumber}',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colorScheme.primary,
                          ),
                        ),
                      ),
                      title:
                          Text(bookmark.label ?? 'Page ${bookmark.pageNumber}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () async {
                          final dao = ref.read(bookmarkDaoProvider);
                          await dao.removeBookmark(fileId, bookmark.pageNumber);
                          ref.invalidate(bookmarksForFileProvider(fileId));
                        },
                      ),
                      onTap: () => onPageTap(bookmark.pageNumber),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
