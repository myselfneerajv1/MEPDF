/// Split PDF screen: extract page ranges or split all pages.
///
/// Reference: UI/UX §tool-screens, PRD §split
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key});

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  String? _selectedFile;
  bool _splitAll = false;
  final _startController = TextEditingController(text: '1');
  final _endController = TextEditingController(text: '1');
  bool _isProcessing = false;

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _pickFile() {
    // TODO: Use file_picker to select PDF
    context.showSnackBar('File picker integration coming');
  }

  Future<void> _split() async {
    if (_selectedFile == null) {
      context.showErrorSnackBar('Select a PDF file first');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(splitPdfProvider);
    final remaining =
        await service.getRemainingUses(AppConstants.dailySplitLimit);
    if (remaining <= 0) {
      if (mounted) {
        context.showErrorSnackBar(
            'Daily split limit reached (${AppConstants.dailySplitLimit}/day)');
      }
      setState(() => _isProcessing = false);
      return;
    }

    if (_splitAll) {
      final result = await service.splitAllPages(inputPath: _selectedFile!);
      if (mounted) {
        setState(() => _isProcessing = false);
        result.when(
          success: (results) => _showSuccessDialog(results.length),
          failure: (msg) => context.showErrorSnackBar('Split failed: $msg'),
        );
      }
    } else {
      final start = int.tryParse(_startController.text) ?? 0;
      final end = int.tryParse(_endController.text) ?? 0;
      if (start < 1 || end < start) {
        context.showErrorSnackBar('Invalid page range');
        setState(() => _isProcessing = false);
        return;
      }

      final result = await service.splitByRanges(
        inputPath: _selectedFile!,
        pageRanges: [(start, end)],
      );

      if (mounted) {
        setState(() => _isProcessing = false);
        result.when(
          success: (results) {
            if (results.isNotEmpty) {
              _showSuccessDialogSingle(
                  results.first.outputPath, results.first.outputSizeBytes);
            }
          },
          failure: (msg) => context.showErrorSnackBar('Split failed: $msg'),
        );
      }
    }
  }

  void _showSuccessDialog(int fileCount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.check_circle,
            color: context.colorScheme.primary, size: 48),
        title: const Text('Split Complete!'),
        content: Text('Created $fileCount PDF files'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialogSingle(String outputPath, int sizeBytes) {
    final sizeMb = (sizeBytes / 1024 / 1024).toStringAsFixed(1);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.check_circle,
            color: context.colorScheme.primary, size: 48),
        title: const Text('Split Complete!'),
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
      appBar: AppBar(title: const Text('Split PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // File picker
            Card(
              child: InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        _selectedFile != null
                            ? Icons.picture_as_pdf
                            : Icons.upload_file,
                        size: 48,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedFile?.split('/').last ?? 'Tap to select a PDF',
                        style: context.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text('Split Mode', style: context.textTheme.titleMedium),
            const SizedBox(height: 8),

            // Split mode toggle
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Page Range'),
                  icon: Icon(Icons.filter_list),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('All Pages'),
                  icon: Icon(Icons.grid_view),
                ),
              ],
              selected: {_splitAll},
              onSelectionChanged: (set) =>
                  setState(() => _splitAll = set.first),
            ),

            const SizedBox(height: 16),

            // Page range inputs (only shown for range mode)
            if (!_splitAll) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _startController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Start page',
                        prefixIcon: Icon(Icons.first_page),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _endController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'End page',
                        prefixIcon: Icon(Icons.last_page),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Extract pages from start to end (inclusive)',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.outline,
                ),
              ),
            ] else
              Text(
                'Each page will be saved as a separate PDF',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.outline,
                ),
              ),

            const SizedBox(height: 32),

            // Split button
            FilledButton.icon(
              onPressed: _isProcessing ? null : _split,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.call_split),
              label: const Text('Split PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
