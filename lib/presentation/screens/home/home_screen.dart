/// Home screen: tool grid + live recent files list.
///
/// Wired to database via Riverpod providers.
/// Reference: UI/UX §home-screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../providers/files/file_providers.dart';
import '../../providers/core/database_providers.dart';
import '../../widgets/files/file_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    // Auto-scan on first launch
    _scanIfEmpty();
  }

  Future<void> _scanIfEmpty() async {
    final files = await ref.read(allFilesProvider.future);
    if (files.isEmpty) {
      _triggerScan();
    }
  }

  Future<void> _triggerScan() async {
    setState(() => _isScanning = true);
    try {
      final scanner = ref.read(fileScannerProvider);
      final count = await scanner.scanDevice();
      if (mounted) {
        context.showSnackBar('Found $count PDF files');
        ref.invalidate(allFilesProvider);
        ref.invalidate(recentFilesProvider);
      }
    } catch (e) {
      if (mounted) context.showErrorSnackBar('Scan failed: $e');
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recentFiles = ref.watch(recentFilesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Pro'),
        actions: [
          if (_isScanning)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _triggerScan,
              tooltip: 'Scan for PDFs',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _triggerScan,
        child: CustomScrollView(
          slivers: [
            // ── Tool Grid ──
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tools', style: context.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    _ToolGrid(),
                  ],
                ),
              ),
            ),

            // ── Recent Files Header ──
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child:
                    Text('Recent Files', style: context.textTheme.titleLarge),
              ),
            ),

            // ── Recent Files List ──
            recentFiles.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline, size: 48),
                        const SizedBox(height: 8),
                        Text('Error: $e'),
                        TextButton(
                            onPressed: _triggerScan,
                            child: const Text('Retry')),
                      ],
                    ),
                  ),
                ),
              ),
              data: (files) {
                if (files.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.description_outlined,
                                size: 64, color: context.colorScheme.outline),
                            const SizedBox(height: 12),
                            Text('No recent files',
                                style: context.textTheme.bodyLarge?.copyWith(
                                    color: context.colorScheme.outline)),
                            const SizedBox(height: 4),
                            Text('Open a PDF to get started',
                                style: context.textTheme.bodyMedium?.copyWith(
                                    color: context.colorScheme.outline)),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _triggerScan,
                              icon: const Icon(Icons.search),
                              label: const Text('Scan Device'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return SliverList.builder(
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
                        ref.invalidate(recentFilesProvider);
                        ref.invalidate(allFilesProvider);
                      },
                    );
                  },
                );
              },
            ),

            // Bottom padding
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tools = [
      _ToolItem(Icons.merge, 'Merge', Colors.blue, RoutePaths.merge),
      _ToolItem(Icons.call_split, 'Split', Colors.orange, RoutePaths.split),
      _ToolItem(Icons.compress, 'Compress', Colors.green, RoutePaths.compress),
      _ToolItem(Icons.image, 'IMG → PDF', Colors.purple, RoutePaths.imageToPdf),
      _ToolItem(Icons.lock, 'Encrypt', Colors.red, RoutePaths.encrypt),
      _ToolItem(Icons.document_scanner, 'Scan', Colors.indigo, RoutePaths.scan),
      _ToolItem(Icons.water, 'Watermark', Colors.teal, RoutePaths.watermark),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return _ToolCard(tool: tool);
      },
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  _ToolItem(this.icon, this.label, this.color, this.route);
}

class _ToolCard extends StatelessWidget {
  final _ToolItem tool;
  const _ToolCard({required this.tool});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push(tool.route),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tool.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(tool.icon, color: tool.color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(tool.label,
                style: context.textTheme.labelMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
