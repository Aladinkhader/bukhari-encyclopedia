
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/hadith_repository.dart';
import '../domain/models/hadith.dart';

final hadithRepositoryProvider =
    Provider<HadithRepository>((ref) {
  return HadithRepository();
});

final hadithsByChapterProvider =
    FutureProvider.family<List<Hadith>, String>(
  (ref, chapterId) async {
    final repository = ref.watch(hadithRepositoryProvider);
    return repository.getHadithsByChapterId(chapterId);
  },
);

final hadithsByBookProvider =
    FutureProvider.family<List<Hadith>, String>(
  (ref, bookId) async {
    final repository = ref.watch(hadithRepositoryProvider);
    return repository.getHadithsByBookId(bookId);
  },
);

final hadithDetailsProvider =
    FutureProvider.family<Hadith?, String>(
  (ref, hadithId) async {
    final repository = ref.watch(hadithRepositoryProvider);
    return repository.getHadithById(hadithId);
  },
);
