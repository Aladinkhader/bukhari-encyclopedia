import 'package:flutter/material.dart';

import '../../domain/models/bookmark.dart';
import 'bookmark_tile.dart';
import 'bookmark_empty_state.dart';

class BookmarksList extends StatelessWidget {
  final List<Bookmark> bookmarks;
  final String Function(String hadithId) getHadithPreview;
  final ValueChanged<Bookmark> onBookmarkTap;
  final ValueChanged<Bookmark>? onRemove;

  const BookmarksList({
    super.key,
    required this.bookmarks,
    required this.getHadithPreview,
    required this.onBookmarkTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (bookmarks.isEmpty) {
      return const BookmarkEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];

        return BookmarkTile(
          bookmark: bookmark,
          hadithPreview: getHadithPreview(bookmark.hadithId),
          onTap: () => onBookmarkTap(bookmark),
          onRemove: onRemove == null
              ? null
              : () => onRemove!(bookmark),
        );
      },
    );
  }
}
