/// Watermark PDF screen: add text watermark to all pages.
///
/// Reference: UI/UX §tool-screens, PRD §watermark
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class WatermarkScreen extends ConsumerStatefulWidget {
  const WatermarkScreen({super.key});

  @override
  ConsumerState<WatermarkScreen> createState() => _WatermarkScreenState();
}

class _WatermarkScreenState extends ConsumerState<WatermarkScreen> {
  String? _selectedFile;
  final _textController = TextEditingController(text: 'CONFIDENTIAL');
  double _fontSize = 72;
  double _opacity = 0.3;
  double _rotation = -45;
  bool _isProcessing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _addWatermark() async {
    if (_selectedFile == null) {
      context.showErrorSnackBar('Select a PDF file first');
      return;
    }
    if (_textController.text.isEmpty) {
      context.showErrorSnackBar('Enter watermark text');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(watermarkPdfProvider);
    final result = await service.addTextWatermark(
      inputPath: _selectedFile!,
      text: _textController.text,
      fontSize: _fontSize,
      opacity: _opacity,
      rotation: _rotation,
    );

    if (mounted) {
      setState(() => _isProcessing = false);
      result.when(
        success: (toolResult) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              icon: Icon(Icons.check_circle,
                  color: context.colorScheme.primary, size: 48),
              title: const Text('Watermark Added!'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close')),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(
                      '${RoutePaths.viewer}?path=${Uri.encodeComponent(toolResult.outputPath)}',
                    );
                  },
                  child: const Text('Open PDF'),
                ),
              ],
            ),
          );
        },
        failure: (msg) => context.showErrorSnackBar('Watermark failed: $msg'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Watermark')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // File picker
            Card(
              child: InkWell(
                onTap: () => context.showSnackBar('File picker coming'),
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
                          _selectedFile?.split('/').last ??
                              'Tap to select a PDF',
                          style: context.textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Watermark text',
                prefixIcon: Icon(Icons.text_fields),
              ),
            ),

            const SizedBox(height: 24),
            Text('Font Size: ${_fontSize.toInt()}',
                style: context.textTheme.titleSmall),
            Slider(
              value: _fontSize,
              min: 24,
              max: 120,
              divisions: 12,
              label: '${_fontSize.toInt()}',
              onChanged: (v) => setState(() => _fontSize = v),
            ),

            Text('Opacity: ${(_opacity * 100).toInt()}%',
                style: context.textTheme.titleSmall),
            Slider(
              value: _opacity,
              min: 0.05,
              max: 0.8,
              divisions: 15,
              label: '${(_opacity * 100).toInt()}%',
              onChanged: (v) => setState(() => _opacity = v),
            ),

            Text('Rotation: ${_rotation.toInt()}°',
                style: context.textTheme.titleSmall),
            Slider(
              value: _rotation,
              min: -90,
              max: 90,
              divisions: 36,
              label: '${_rotation.toInt()}°',
              onChanged: (v) => setState(() => _rotation = v),
            ),

            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isProcessing ? null : _addWatermark,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.water),
              label: const Text('Add Watermark'),
            ),
          ],
        ),
      ),
    );
  }
}
