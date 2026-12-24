
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/encyclopedia_content_loader.dart';
import '../data/repositories/chapter_repository.dart';
import '../domain/models/chapter.dart';
import 'book_provider.dart';

final chapterRepositoryProvider =
    Provider<ChapterRepository>((ref) {
  return ChapterRepository();
});

final chaptersProvider =
    FutureProvider.family<List<Chapter>, String>(
  (ref, bookId) async {
    // Ensure the parent book exists before inserting chapters.
    await ref.watch(booksProvider.future);

    final repository = ref.watch(chapterRepositoryProvider);

    var chapters = await repository.getChaptersByBookId(bookId);

    if (chapters.isEmpty) {
      final loader = EncyclopediaContentLoader();
      final data = await loader.loadChapters();

      final importedChapters = data
          .where((item) => item['book_id'].toString() == bookId)
          .map((item) => Chapter.fromJson(item))
          .toList();

      if (importedChapters.isNotEmpty) {
        await repository.insertChapters(importedChapters);
        chapters = await repository.getChaptersByBookId(bookId);
      }
    }

    return chapters;
  },
);
