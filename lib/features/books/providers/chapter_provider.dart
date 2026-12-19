
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/chapter_repository.dart';
import '../domain/models/chapter.dart';

final chapterRepositoryProvider =
    Provider<ChapterRepository>((ref) {
  return ChapterRepository();
});

final chaptersProvider =
    FutureProvider.family<List<Chapter>, String>(
  (ref, bookId) async {
    final repository = ref.watch(chapterRepositoryProvider);
    return repository.getChaptersByBookId(bookId);
  },
);
