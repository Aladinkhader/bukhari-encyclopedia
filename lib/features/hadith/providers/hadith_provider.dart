
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/encyclopedia_content_loader.dart';
import '../../../narrators/data/repositories/narrator_repository.dart';
import '../../../narrators/domain/models/narrator.dart';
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

    var hadiths = await repository.getHadithsByChapterId(chapterId);

    if (hadiths.isEmpty) {
      final loader = EncyclopediaContentLoader();

      final hadithData = await loader.loadHadiths();

      final importedHadiths = hadithData
          .where(
            (item) => item['chapter_id'].toString() == chapterId,
          )
          .map((item) => Hadith.fromJson(item))
          .toList();

      if (importedHadiths.isNotEmpty) {
        final narratorData = await loader.loadNarrators();

        if (narratorData.isNotEmpty) {
          final narratorRepository = NarratorRepository();

          await narratorRepository.insertNarrators(
            narratorData
                .map((item) => Narrator.fromJson(item))
                .toList(),
          );
        }

        await repository.insertHadiths(importedHadiths);

        hadiths = await repository.getHadithsByChapterId(chapterId);
      }
    }

    return hadiths;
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
