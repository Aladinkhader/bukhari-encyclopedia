
import 'package:flutter/material.dart';

import '../../domain/models/bookmark.dart';
import '../widgets/bookmarks_list.dart';

class BookmarksPage extends StatelessWidget {
  final List<Bookmark> bookmarks;
  final String Function(String hadithId) getHadithPreview;
  final ValueChanged<Bookmark> onBookmarkTap;
  final ValueChanged<Bookmark>? onRemove;

  const BookmarksPage({
    super.key,
    required this.bookmarks,
    required this.getHadithPreview,
    required this.onBookmarkTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الأحاديث المحفوظة',
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
      ),
      body: BookmarksList(
        bookmarks: bookmarks,
        getHadithPreview: getHadithPreview,
        onBookmarkTap: onBookmarkTap,
        onRemove: onRemove,
      ),
    );
  }
}
