/// Recycle bin screen: shows soft-deleted files with restore/delete actions.
///
/// Reference: UI/UX §file-management, PRD §recycle-bin
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';

class RecycleBinScreen extends ConsumerStatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  ConsumerState<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends ConsumerState<RecycleBinScreen> {
  List<RecycleBinEntry> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _loading = true);
    final dao = ref.read(recycleBinDaoProvider);
    final items = await dao.getAllItems();
    if (mounted)
      setState(() {
        _items = items;
        _loading = false;
      });
  }

  Future<void> _restore(RecycleBinEntry item) async {
    final dao = ref.read(recycleBinDaoProvider);
    await dao.restoreItem(item.id);
    if (mounted) {
      context.showSnackBar('${item.name} restored');
      _loadItems();
    }
  }

  Future<void> _permanentDelete(RecycleBinEntry item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: Text('${item.name} will be permanently removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final dao = ref.read(recycleBinDaoProvider);
      await dao.permanentlyDelete(item.id);
      if (mounted) {
        context.showSnackBar('${item.name} permanently deleted');
        _loadItems();
      }
    }
  }

  Future<void> _emptyAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Empty recycle bin?'),
        content: Text('${_items.length} files will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error),
            child: const Text('Empty All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final dao = ref.read(recycleBinDaoProvider);
      await dao.emptyAll();
      if (mounted) {
        context.showSnackBar('Recycle bin emptied');
        _loadItems();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recycle Bin'),
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: _emptyAll,
              tooltip: 'Empty recycle bin',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delete_outline,
                          size: 80, color: context.colorScheme.outline),
                      const SizedBox(height: 16),
                      Text('Recycle bin is empty',
                          style: context.textTheme.titleMedium
                              ?.copyWith(color: context.colorScheme.outline)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final daysSince =
                        DateTime.now().difference(item.deletedAt).inDays;
                    final sizeMb =
                        (item.sizeBytes / 1024 / 1024).toStringAsFixed(1);

                    return Dismissible(
                      key: ValueKey(item.id),
                      background: Container(
                        color: Colors.green,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: const Icon(Icons.restore, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete_forever,
                            color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          await _restore(item);
                          return true;
                        } else {
                          await _permanentDelete(item);
                          return false;
                        }
                      },
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 52,
                          decoration: BoxDecoration(
                            color: context.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.picture_as_pdf,
                              color: context.colorScheme.error, size: 24),
                        ),
                        title: Text(item.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle:
                            Text('$sizeMb MB • Deleted ${daysSince}d ago'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.restore),
                              onPressed: () => _restore(item),
                              tooltip: 'Restore',
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_forever,
                                  color: context.colorScheme.error),
                              onPressed: () => _permanentDelete(item),
                              tooltip: 'Delete permanently',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
