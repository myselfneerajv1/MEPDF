/// Search overlay for PDF text search.
///
/// Shows search input + result count + prev/next navigation.
/// Reference: UI/UX §viewer
library;

import 'package:flutter/material.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';

class SearchOverlay extends StatefulWidget {
  final void Function(String query) onSearch;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;
  final int resultCount;
  final int currentResult;

  const SearchOverlay({
    super.key,
    required this.onSearch,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
    required this.resultCount,
    required this.currentResult,
  });

  @override
  State<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<SearchOverlay> {
  final _controller = TextEditingController();
  bool _hasSearched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      color: context.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // Search input
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search in PDF...',
                  border: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                ),
                onSubmitted: (query) {
                  if (query.isNotEmpty) {
                    widget.onSearch(query);
                    setState(() => _hasSearched = true);
                  }
                },
              ),
            ),

            // Result count
            if (_hasSearched)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  widget.resultCount > 0
                      ? '${widget.currentResult + 1}/${widget.resultCount}'
                      : 'No results',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.outline,
                  ),
                ),
              ),

            // Navigation buttons
            if (_hasSearched && widget.resultCount > 0) ...[
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_up, size: 20),
                onPressed: widget.onPrevious,
                tooltip: 'Previous result',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                onPressed: widget.onNext,
                tooltip: 'Next result',
                visualDensity: VisualDensity.compact,
              ),
            ],

            // Close button
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: widget.onClose,
              tooltip: 'Close search',
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
