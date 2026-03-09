/// Scan screen: capture pages with camera and create a PDF.
///
/// Reference: UI/UX §tool-screens, PRD §scan
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final List<String> _capturedPages = [];
  bool _isProcessing = false;

  void _captureImage() {
    // TODO: Use image_picker to capture from camera
    context.showSnackBar('Camera capture will be integrated');
  }

  void _removePage(int index) {
    setState(() => _capturedPages.removeAt(index));
  }

  Future<void> _createPdf() async {
    if (_capturedPages.isEmpty) {
      context.showErrorSnackBar('Capture at least one page');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(imageToPdfProvider);
    final remaining =
        await service.getRemainingUses(AppConstants.dailyScanLimit);
    if (remaining <= 0) {
      if (mounted) {
        context.showErrorSnackBar(
            'Daily scan limit reached (${AppConstants.dailyScanLimit}/day)');
      }
      setState(() => _isProcessing = false);
      return;
    }

    final result = await service.convert(
      imagePaths: _capturedPages,
      outputName: 'scan_${DateTime.now().millisecondsSinceEpoch}',
    );

    if (mounted) {
      setState(() => _isProcessing = false);
      result.when(
        success: (toolResult) {
          _showSuccessDialog(toolResult.outputPath, toolResult.outputSizeBytes);
        },
        failure: (msg) => context.showErrorSnackBar('Scan failed: $msg'),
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
        title: const Text('Scan Complete!'),
        content: Text('${_capturedPages.length} pages → PDF ($sizeMb MB)'),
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
        title: const Text('Scan to PDF'),
        actions: [
          if (_capturedPages.isNotEmpty)
            FilledButton(
              onPressed: _isProcessing ? null : _createPdf,
              child: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create PDF'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _capturedPages.isEmpty
          ? _EmptyState(onCapture: _captureImage)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _capturedPages.length,
              itemBuilder: (context, index) {
                final path = _capturedPages[index];
                final name = path.split('/').last;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                    title: Text('Page ${index + 1}'),
                    subtitle: Text(name,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _removePage(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _captureImage,
        icon: const Icon(Icons.camera_alt),
        label: Text(_capturedPages.isEmpty ? 'Scan Page' : 'Add Page'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCapture;
  const _EmptyState({required this.onCapture});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.document_scanner,
              size: 80, color: context.colorScheme.outline),
          const SizedBox(height: 16),
          Text('Scan documents to PDF',
              style: context.textTheme.titleMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 8),
          Text('Use your camera to capture pages',
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colorScheme.outline)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onCapture,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Start Scanning'),
          ),
        ],
      ),
    );
  }
}
