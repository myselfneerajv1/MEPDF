/// Compress PDF screen: pick a PDF, choose level, compress.
///
/// Reference: UI/UX §tool-screens, PRD §compress
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/data/services/tools/compress_pdf_service.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class CompressScreen extends ConsumerStatefulWidget {
  const CompressScreen({super.key});

  @override
  ConsumerState<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends ConsumerState<CompressScreen> {
  String? _selectedFile;
  CompressionLevel _level = CompressionLevel.medium;
  bool _isProcessing = false;

  void _pickFile() {
    // TODO: Use file_picker
    context.showSnackBar('File picker integration coming');
  }

  Future<void> _compress() async {
    if (_selectedFile == null) {
      context.showErrorSnackBar('Select a PDF file first');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(compressPdfProvider);
    final remaining =
        await service.getRemainingUses(AppConstants.dailyCompressLimit);
    if (remaining <= 0) {
      if (mounted) context.showErrorSnackBar('Daily compress limit reached');
      setState(() => _isProcessing = false);
      return;
    }

    final result = await service.compress(
      inputPath: _selectedFile!,
      level: _level,
    );

    if (mounted) {
      setState(() => _isProcessing = false);
      result.when(
        success: (toolResult) {
          final inputSize = File(_selectedFile!).lengthSync();
          final savings = ((1 - toolResult.outputSizeBytes / inputSize) * 100)
              .toStringAsFixed(1);
          _showResult(toolResult.outputPath, toolResult.outputSizeBytes,
              inputSize, savings);
        },
        failure: (msg) => context.showErrorSnackBar('Compress failed: $msg'),
      );
    }
  }

  void _showResult(String path, int outputSize, int inputSize, String savings) {
    final inputMb = (inputSize / 1024 / 1024).toStringAsFixed(1);
    final outputMb = (outputSize / 1024 / 1024).toStringAsFixed(1);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.check_circle,
            color: context.colorScheme.primary, size: 48),
        title: const Text('Compression Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _InfoRow('Input', '$inputMb MB'),
            _InfoRow('Output', '$outputMb MB'),
            _InfoRow('Savings', '$savings%'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push(
                  '${RoutePaths.viewer}?path=${Uri.encodeComponent(path)}');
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
      appBar: AppBar(title: const Text('Compress PDF')),
      body: Padding(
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
                        _selectedFile != null
                            ? _selectedFile!.split('/').last
                            : 'Tap to select a PDF',
                        style: context.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Compression level
            Text('Compression Level', style: context.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<CompressionLevel>(
              segments: const [
                ButtonSegment(
                  value: CompressionLevel.low,
                  label: Text('Low'),
                  icon: Icon(Icons.speed),
                ),
                ButtonSegment(
                  value: CompressionLevel.medium,
                  label: Text('Medium'),
                  icon: Icon(Icons.tune),
                ),
                ButtonSegment(
                  value: CompressionLevel.high,
                  label: Text('High'),
                  icon: Icon(Icons.compress),
                ),
              ],
              selected: {_level},
              onSelectionChanged: (set) => setState(() => _level = set.first),
            ),

            const SizedBox(height: 8),
            Text(
              switch (_level) {
                CompressionLevel.low => 'Fast, minimal size reduction',
                CompressionLevel.medium => 'Balanced quality and size',
                CompressionLevel.high =>
                  'Maximum compression, may reduce quality',
              },
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.outline,
              ),
            ),

            const Spacer(),

            // Compress button
            FilledButton.icon(
              onPressed: _isProcessing ? null : _compress,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.compress),
              label: const Text('Compress'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: context.textTheme.bodyMedium),
          Text(value, style: context.textTheme.titleSmall),
        ],
      ),
    );
  }
}
