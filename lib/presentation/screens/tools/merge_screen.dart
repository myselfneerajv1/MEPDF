/// Merge PDF screen: pick multiple PDFs, reorder, then merge.
///
/// Reference: UI/UX §tool-screens, PRD §merge
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key});

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final List<String> _selectedFiles = [];
  bool _isProcessing = false;

  void _addFile() {
    // TODO: Use file_picker to select PDFs
    context
        .showSnackBar('File picker will be added - for now add from browser');
  }

  void _removeFile(int index) {
    setState(() => _selectedFiles.removeAt(index));
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _selectedFiles.removeAt(oldIndex);
      _selectedFiles.insert(newIndex, item);
    });
  }

  Future<void> _merge() async {
    if (_selectedFiles.length < 2) {
      context.showErrorSnackBar('Select at least 2 PDF files');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(mergePdfProvider);

    // Check daily limit
    final remaining =
        await service.getRemainingUses(AppConstants.dailyMergeLimit);
    if (remaining <= 0) {
      if (mounted) {
        context.showErrorSnackBar(
            'Daily merge limit reached (${AppConstants.dailyMergeLimit}/day)');
      }
      setState(() => _isProcessing = false);
      return;
    }

    final result = await service.merge(inputPaths: _selectedFiles);

    if (mounted) {
      setState(() => _isProcessing = false);

      result.when(
        success: (toolResult) {
          _showSuccessDialog(toolResult.outputPath, toolResult.outputSizeBytes);
        },
        failure: (message) {
          context.showErrorSnackBar('Merge failed: $message');
        },
      );
    }
  }

  void _showSuccessDialog(String outputPath, int sizeBytes) {
    final sizeMb = (sizeBytes / 1024 / 1024).toStringAsFixed(1);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.check_circle,
            color: context.colorScheme.primary, size: 48),
        title: const Text('Merge Complete!'),
        content: Text('Output: $sizeMb MB'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push(
                '${RoutePaths.viewer}?path=${Uri.encodeComponent(outputPath)}',
              );
            },
            child: const Text('Open PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merge PDFs'),
        actions: [
          if (_selectedFiles.length >= 2)
            FilledButton(
              onPressed: _isProcessing ? null : _merge,
              child: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Merge'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _selectedFiles.isEmpty
          ? _EmptyState(onAdd: _addFile)
          : ReorderableListView.builder(
              itemCount: _selectedFiles.length,
              onReorder: _reorder,
              itemBuilder: (context, index) {
                final path = _selectedFiles[index];
                final name = path.split('/').last;
                return ListTile(
                  key: ValueKey(path),
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title:
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(path.split('/').reversed.skip(1).first),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => _removeFile(index),
                  ),
                );
              },
            ),
      floatingActionButton: _selectedFiles.isNotEmpty
          ? FloatingActionButton(
              onPressed: _addFile,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.merge, size: 80, color: context.colorScheme.outline),
          const SizedBox(height: 16),
          Text('Select PDFs to merge',
              style: context.textTheme.titleMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 8),
          Text('Files will be combined in the order selected',
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add PDFs'),
          ),
        ],
      ),
    );
  }
}
