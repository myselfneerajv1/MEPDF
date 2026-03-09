/// File details dialog: shows metadata about a PDF file.
///
/// Reference: UI/UX §file-browser
library;

import 'package:flutter/material.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';

class FileDetailsDialog extends StatelessWidget {
  final FileEntry file;

  const FileDetailsDialog({super.key, required this.file});

  static Future<void> show(BuildContext context, FileEntry file) {
    return showDialog(
      context: context,
      builder: (_) => FileDetailsDialog(file: file),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizeMb = (file.sizeBytes / 1024 / 1024).toStringAsFixed(2);
    final sizeKb = (file.sizeBytes / 1024).toStringAsFixed(0);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.picture_as_pdf, color: context.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(file.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DetailRow(Icons.folder_outlined, 'Path', file.path),
          _DetailRow(Icons.straighten, 'Size',
              file.sizeBytes > 1024 * 1024 ? '$sizeMb MB' : '$sizeKb KB'),
          _DetailRow(
              Icons.edit_calendar, 'Modified', _formatDate(file.modifiedAt)),
          if (file.lastOpenedAt != null)
            _DetailRow(Icons.visibility, 'Last Opened',
                _formatDate(file.lastOpenedAt!)),
          _DetailRow(Icons.star, 'Favorite', file.isFavorite ? 'Yes' : 'No'),
          _DetailRow(Icons.countertops, 'Times Opened', '${file.viewCount}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: context.colorScheme.outline),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(label,
                style: context.textTheme.bodySmall
                    ?.copyWith(color: context.colorScheme.outline)),
          ),
          Expanded(
            child: Text(value,
                style: context.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
