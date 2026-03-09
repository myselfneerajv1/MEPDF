/// Encrypt PDF screen: add password protection.
///
/// Reference: UI/UX §tool-screens, PRD §encrypt
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/tools/tool_providers.dart';

class EncryptScreen extends ConsumerStatefulWidget {
  const EncryptScreen({super.key});

  @override
  ConsumerState<EncryptScreen> createState() => _EncryptScreenState();
}

class _EncryptScreenState extends ConsumerState<EncryptScreen> {
  String? _selectedFile;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _allowPrinting = false;
  bool _allowCopying = false;
  bool _isProcessing = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _encrypt() async {
    if (_selectedFile == null) {
      context.showErrorSnackBar('Select a PDF file first');
      return;
    }
    if (_passwordController.text.isEmpty) {
      context.showErrorSnackBar('Enter a password');
      return;
    }
    if (_passwordController.text != _confirmController.text) {
      context.showErrorSnackBar('Passwords do not match');
      return;
    }
    if (_passwordController.text.length < 4) {
      context.showErrorSnackBar('Password must be at least 4 characters');
      return;
    }

    setState(() => _isProcessing = true);

    final service = ref.read(encryptPdfProvider);
    final result = await service.encrypt(
      inputPath: _selectedFile!,
      userPassword: _passwordController.text,
      allowPrinting: _allowPrinting,
      allowCopying: _allowCopying,
    );

    if (mounted) {
      setState(() => _isProcessing = false);
      result.when(
        success: (toolResult) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              icon: Icon(Icons.lock,
                  color: context.colorScheme.primary, size: 48),
              title: const Text('Encryption Complete!'),
              content: const Text('PDF is now password protected with AES-256'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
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
        failure: (msg) => context.showErrorSnackBar('Encryption failed: $msg'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Encrypt PDF')),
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
                        _selectedFile != null
                            ? _selectedFile!.split('/').last
                            : 'Tap to select a PDF',
                        style: context.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text('Password', style: context.textTheme.titleMedium),
            const SizedBox(height: 8),

            // Password fields
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),

            const SizedBox(height: 24),
            Text('Permissions', style: context.textTheme.titleMedium),
            const SizedBox(height: 8),

            SwitchListTile(
              title: const Text('Allow Printing'),
              value: _allowPrinting,
              onChanged: (v) => setState(() => _allowPrinting = v),
            ),
            SwitchListTile(
              title: const Text('Allow Copying Text'),
              value: _allowCopying,
              onChanged: (v) => setState(() => _allowCopying = v),
            ),

            const SizedBox(height: 24),

            // Encrypt button
            FilledButton.icon(
              onPressed: _isProcessing ? null : _encrypt,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock),
              label: const Text('Encrypt PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
