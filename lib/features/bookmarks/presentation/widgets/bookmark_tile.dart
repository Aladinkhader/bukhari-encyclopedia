
import 'package:flutter/material.dart';

import '../../domain/models/bookmark.dart';

class BookmarkTile extends StatelessWidget {
  final Bookmark bookmark;
  final String hadithPreview;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const BookmarkTile({
    super.key,
    required this.bookmark,
    required this.hadithPreview,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: ListTile(
        onTap: onTap,
        textDirection: TextDirection.rtl,
        leading: Icon(
          Icons.bookmark,
          color: colors.primary,
        ),
        title: Text(
          'الحديث رقم ${bookmark.hadithId}',
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(
              hadithPreview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
            ),
            if (bookmark.note != null &&
                bookmark.note!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'ملاحظتي: ${bookmark.note}',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: colors.secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        trailing: onRemove == null
            ? null
            : IconButton(
                tooltip: 'إزالة من المحفوظات',
                icon: const Icon(Icons.delete_outline),
                onPressed: onRemove,
              ),
      ),
    );
  }
}
