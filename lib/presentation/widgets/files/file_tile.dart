/// File tile widget: displays a single PDF file in list/grid view.
///
/// Shows: icon + name + size + date + favorite toggle
/// Reference: UI/UX §file-browser
library;

import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/database/app_database.dart';

class FileTile extends StatelessWidget {
  final FileEntry file;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onFavoriteTap;

  const FileTile({
    super.key,
    required this.file,
    this.onTap,
    this.onLongPress,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 52,
        decoration: BoxDecoration(
          color: context.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          Icons.picture_as_pdf,
          color: context.colorScheme.primary,
          size: 24,
        ),
      ),
      title: Text(
        file.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge,
      ),
      subtitle: Text(
        '${_formatSize(file.sizeBytes)} • ${_formatDate(file.modifiedAt)}',
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.outline,
        ),
      ),
      trailing: IconButton(
        icon: Icon(
          file.isFavorite ? Icons.star : Icons.star_outline,
          color: file.isFavorite
              ? context.colorScheme.tertiary
              : context.colorScheme.outline,
        ),
        onPressed: onFavoriteTap,
        tooltip: file.isFavorite ? 'Remove from favorites' : 'Add to favorites',
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
