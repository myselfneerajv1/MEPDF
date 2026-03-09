/// PDF Viewer screen: renders PDF with Syncfusion, toolbar, reading modes,
/// bookmark toggle, search, and page navigation.
///
/// Reference: UI/UX §viewer-screens, STATE_MANAGEMENT §6.1
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';
import 'package:pdf_pro_editor/presentation/providers/viewer/viewer_providers.dart';
import 'package:pdf_pro_editor/presentation/providers/viewer/bookmark_providers.dart';
import 'package:pdf_pro_editor/presentation/providers/files/file_providers.dart';
import 'package:pdf_pro_editor/presentation/widgets/viewer/bookmarks_panel.dart';
import 'package:pdf_pro_editor/presentation/widgets/viewer/search_overlay.dart';

class PdfViewerScreen extends ConsumerStatefulWidget {
  final String filePath;

  const PdfViewerScreen({super.key, required this.filePath});

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  late final PdfViewerController _pdfController;
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  PdfTextSearchResult? _searchResult;
  bool _showSearch = false;
  int _totalPages = 0;
  int _currentPage = 0;
  int? _fileId;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _markAsOpened();
  }

  Future<void> _markAsOpened() async {
    // Look up the file in DB and mark as opened
    final dao = ref.read(fileDaoProvider);
    final entry = await dao.getFileByPath(widget.filePath);
    if (entry != null) {
      _fileId = entry.id;
      await dao.markAsOpenedRaw(entry.id);
      // Refresh recent files list
      ref.invalidate(recentFilesProvider);
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    _searchResult?.clear();
    super.dispose();
  }

  void _onDocumentLoaded(PdfDocumentLoadedDetails details) {
    setState(() {
      _totalPages = details.document.pages.count;
      _currentPage = 1;
    });
  }

  void _onPageChanged(PdfPageChangedDetails details) {
    setState(() {
      _currentPage = details.newPageNumber;
    });
    ref.read(currentPageProvider(widget.filePath).notifier).state =
        details.newPageNumber;
  }

  @override
  Widget build(BuildContext context) {
    final readingMode = ref.watch(readingModeProvider);
    final panel = ref.watch(viewerPanelProvider);
    final fileName = widget.filePath.split('/').last.replaceAll('.pdf', '');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          // Reading mode toggle
          IconButton(
            icon: Icon(_readingModeIcon(readingMode)),
            onPressed: _cycleReadingMode,
            tooltip: 'Reading mode',
          ),
          // Bookmark toggle
          if (_fileId != null)
            _BookmarkButton(
              fileId: _fileId!,
              currentPage: _currentPage,
            ),
          // Search toggle
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) _searchResult?.clear();
              });
            },
            tooltip: 'Search in PDF',
          ),
          // More menu
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'bookmarks':
                  ref.read(viewerPanelProvider.notifier).state =
                      panel == ViewerPanel.bookmarks
                          ? ViewerPanel.none
                          : ViewerPanel.bookmarks;
                case 'goto':
                  _showGoToPageDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'bookmarks',
                child: Row(
                  children: [
                    Icon(Icons.bookmark_outline),
                    SizedBox(width: 12),
                    Text('Bookmarks'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'goto',
                child: Row(
                  children: [
                    Icon(Icons.format_list_numbered),
                    SizedBox(width: 12),
                    Text('Go to page'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── PDF Viewer ──
          ColorFiltered(
            colorFilter: _getColorFilter(readingMode),
            child: SfPdfViewer.file(
              File(widget.filePath),
              key: _pdfViewerKey,
              controller: _pdfController,
              onDocumentLoaded: _onDocumentLoaded,
              onPageChanged: _onPageChanged,
              canShowScrollHead: true,
              canShowPaginationDialog: false,
              pageSpacing: 4,
            ),
          ),

          // ── Search Overlay ──
          if (_showSearch)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SearchOverlay(
                onSearch: (query) {
                  _searchResult = _pdfController.searchText(query);
                  setState(() {});
                },
                onNext: () => _searchResult?.nextInstance(),
                onPrevious: () => _searchResult?.previousInstance(),
                onClose: () {
                  setState(() {
                    _showSearch = false;
                    _searchResult?.clear();
                  });
                },
                resultCount: _searchResult?.totalInstanceCount ?? 0,
                currentResult: _searchResult?.currentInstanceIndex ?? 0,
              ),
            ),

          // ── Bookmarks Panel ──
          if (panel == ViewerPanel.bookmarks && _fileId != null)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 280,
              child: BookmarksPanel(
                fileId: _fileId!,
                onPageTap: (page) {
                  _pdfController.jumpToPage(page);
                  ref.read(viewerPanelProvider.notifier).state =
                      ViewerPanel.none;
                },
              ),
            ),

          // ── Page Indicator ──
          if (_totalPages > 0)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surface.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Text(
                    'Page $_currentPage of $_totalPages',
                    style: context.textTheme.labelLarge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _cycleReadingMode() {
    final current = ref.read(readingModeProvider);
    final next = switch (current) {
      ReadingMode.day => ReadingMode.night,
      ReadingMode.night => ReadingMode.sepia,
      ReadingMode.sepia => ReadingMode.day,
    };
    ref.read(readingModeProvider.notifier).state = next;
  }

  IconData _readingModeIcon(ReadingMode mode) => switch (mode) {
        ReadingMode.day => Icons.wb_sunny_outlined,
        ReadingMode.night => Icons.dark_mode_outlined,
        ReadingMode.sepia => Icons.auto_stories_outlined,
      };

  ColorFilter _getColorFilter(ReadingMode mode) => switch (mode) {
        ReadingMode.day =>
          const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
        ReadingMode.night => const ColorFilter.matrix([
            -1,
            0,
            0,
            0,
            255,
            0,
            -1,
            0,
            0,
            255,
            0,
            0,
            -1,
            0,
            255,
            0,
            0,
            0,
            1,
            0,
          ]),
        ReadingMode.sepia => const ColorFilter.matrix([
            0.393,
            0.769,
            0.189,
            0,
            0,
            0.349,
            0.686,
            0.168,
            0,
            0,
            0.272,
            0.534,
            0.131,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
      };

  void _showGoToPageDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Go to page'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '1 - $_totalPages',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final page = int.tryParse(controller.text);
              if (page != null && page >= 1 && page <= _totalPages) {
                _pdfController.jumpToPage(page);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }
}

/// Bookmark button that checks if current page is bookmarked
class _BookmarkButton extends ConsumerWidget {
  final int fileId;
  final int currentPage;

  const _BookmarkButton({
    required this.fileId,
    required this.currentPage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarked = ref.watch(
      isPageBookmarkedProvider((fileId: fileId, page: currentPage)),
    );

    return isBookmarked.when(
      data: (bookmarked) => IconButton(
        icon: Icon(
          bookmarked ? Icons.bookmark : Icons.bookmark_outline,
          color: bookmarked ? context.colorScheme.primary : null,
        ),
        onPressed: () async {
          final dao = ref.read(bookmarkDaoProvider);
          if (bookmarked) {
            await dao.removeBookmark(fileId, currentPage);
          } else {
            await dao.addBookmark(fileId, currentPage);
          }
          // Refresh bookmark state
          ref.invalidate(
              isPageBookmarkedProvider((fileId: fileId, page: currentPage)));
          ref.invalidate(bookmarksForFileProvider(fileId));
        },
        tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark this page',
      ),
      loading: () => const SizedBox(width: 48),
      error: (_, __) => const SizedBox(width: 48),
    );
  }
}
