/// Image to PDF screen: select images, reorder, convert to PDF.
///
/// Reference: UI/UX §tool-screens, PRD §convert
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class ImageToPdfScreen extends ConsumerStatefulWidget {
  const ImageToPdfScreen({super.key});

  @override
  ConsumerState<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends ConsumerState<ImageToPdfScreen> {
  final List<String> _selectedImages = [];
  bool _isProcessing = false;

  void _addImages() {
    // TODO: Use image_picker / file_picker to select images
    context.showSnackBar('Image picker will be integrated');
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _selectedImages.removeAt(oldIndex);
      _selectedImages.insert(newIndex, item);
    });
  }

  Future<void> _convert() async {
    if (_selectedImages.isEmpty) {
      context.showErrorSnackBar('Select at least one image');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(imageToPdfProvider);
    final remaining =
        await service.getRemainingUses(AppConstants.dailyConvertLimit);
    if (remaining <= 0) {
      if (mounted) {
        context.showErrorSnackBar(
            'Daily convert limit reached (${AppConstants.dailyConvertLimit}/day)');
      }
      setState(() => _isProcessing = false);
      return;
    }

    final result = await service.convert(imagePaths: _selectedImages);

    if (mounted) {
      setState(() => _isProcessing = false);
      result.when(
        success: (toolResult) {
          _showSuccessDialog(toolResult.outputPath, toolResult.outputSizeBytes);
        },
        failure: (msg) => context.showErrorSnackBar('Conversion failed: $msg'),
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
        title: const Text('Conversion Complete!'),
        content: Text('${_selectedImages.length} images → PDF ($sizeMb MB)'),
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
        title: const Text('Image to PDF'),
        actions: [
          if (_selectedImages.isNotEmpty)
            FilledButton(
              onPressed: _isProcessing ? null : _convert,
              child: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Convert'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _selectedImages.isEmpty
          ? _EmptyState(onAdd: _addImages)
          : ReorderableListView.builder(
              itemCount: _selectedImages.length,
              onReorder: _reorder,
              itemBuilder: (context, index) {
                final path = _selectedImages[index];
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
                    onPressed: () => _removeImage(index),
                  ),
                );
              },
            ),
      floatingActionButton: _selectedImages.isNotEmpty
          ? FloatingActionButton(
              onPressed: _addImages,
              child: const Icon(Icons.add_photo_alternate),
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
          Icon(Icons.image, size: 80, color: context.colorScheme.outline),
          const SizedBox(height: 16),
          Text('Select images to convert',
              style: context.textTheme.titleMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 8),
          Text('Images will be added in the order you select them',
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('Add Images'),
          ),
        ],
      ),
    );
  }
}
