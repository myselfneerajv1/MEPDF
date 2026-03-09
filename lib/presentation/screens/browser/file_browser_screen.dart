/// File browser screen: lists all PDFs with sort, search, and scan.
///
/// Wired to database with live Stream updates.
/// Reference: UI/UX §file-browser
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../providers/files/file_providers.dart';
import '../../providers/core/database_providers.dart';
import '../../widgets/files/file_tile.dart';

class FileBrowserScreen extends ConsumerStatefulWidget {
  const FileBrowserScreen({super.key});

  @override
  ConsumerState<FileBrowserScreen> createState() => _FileBrowserScreenState();
}

class _FileBrowserScreenState extends ConsumerState<FileBrowserScreen> {
  bool _isSearching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filesAsync = _isSearching
        ? ref.watch(fileSearchResultsProvider)
        : ref.watch(allFilesProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search files...',
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (query) {
                  ref.read(fileSearchQueryProvider.notifier).state = query;
                },
              )
            : const Text('Files'),
        actions: [
          // Search toggle
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(fileSearchQueryProvider.notifier).state = '';
                }
              });
            },
            tooltip: _isSearching ? 'Close search' : 'Search files',
          ),
          // Sort
          if (!_isSearching)
            PopupMenuButton<FileSortMode>(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort by',
              onSelected: (mode) {
                ref.read(fileSortProvider.notifier).state = mode;
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: FileSortMode.name, child: Text('Name')),
                const PopupMenuItem(
                    value: FileSortMode.date, child: Text('Date modified')),
                const PopupMenuItem(
                    value: FileSortMode.size, child: Text('Size')),
              ],
            ),
        ],
      ),
      body: filesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 8),
              Text('Error loading files: $e'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(allFilesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (files) {
          if (files.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open,
                      size: 80, color: context.colorScheme.outline),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching ? 'No results found' : 'No PDF files found',
                    style: context.textTheme.titleMedium
                        ?.copyWith(color: context.colorScheme.outline),
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(height: 8),
                    Text('Tap the button below to scan your device',
                        style: context.textTheme.bodyMedium
                            ?.copyWith(color: context.colorScheme.outline)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () async {
                        final scanner = ref.read(fileScannerProvider);
                        final count = await scanner.scanDevice();
                        if (mounted) {
                          context.showSnackBar('Found $count PDF files');
                          ref.invalidate(allFilesProvider);
                        }
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Scan Device'),
                    ),
                  ],
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              final file = files[index];
              return FileTile(
                file: file,
                onTap: () {
                  context.push(
                    '${RoutePaths.viewer}?path=${Uri.encodeComponent(file.path)}',
                  );
                },
                onFavoriteTap: () async {
                  final dao = ref.read(fileDaoProvider);
                  await dao.toggleFavorite(file.id, !file.isFavorite);
                  ref.invalidate(allFilesProvider);
                },
                onLongPress: () => _showFileActions(context, file),
              );
            },
          );
        },
      ),
    );
  }

  void _showFileActions(BuildContext context, dynamic file) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: const Text('Open'),
            onTap: () {
              Navigator.pop(ctx);
              context.showSnackBar('Viewer coming in Phase 2');
            },
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Share'),
            onTap: () {
              Navigator.pop(ctx);
              // TODO: implement share
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Details'),
            onTap: () {
              Navigator.pop(ctx);
              // TODO: show file details dialog
            },
          ),
          ListTile(
            leading:
                Icon(Icons.delete_outline, color: context.colorScheme.error),
            title: Text('Delete',
                style: TextStyle(color: context.colorScheme.error)),
            onTap: () {
              Navigator.pop(ctx);
              // TODO: move to recycle bin
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
