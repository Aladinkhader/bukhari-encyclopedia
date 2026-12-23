
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../narrators/data/repositories/narrator_repository.dart';
import '../../../narrators/domain/models/narrator.dart';
import '../data/repositories/hadith_repository.dart';
import '../data/services/bukhari_source_importer.dart';
import '../domain/models/hadith.dart';

final hadithRepositoryProvider =
    Provider<HadithRepository>((ref) {
  return HadithRepository();
});

Future<Map<String, int>>? _bukhariImportFuture;

Future<void> _ensureBukhariImported() async {
  _bukhariImportFuture ??=
      BukhariSourceImporter().importRemote().catchError(
    (Object error) {
      _bukhariImportFuture = null;
      throw error;
    },
  );

  await _bukhariImportFuture;
}

final hadithsByChapterProvider =
    FutureProvider.family<List<Hadith>, String>(
  (ref, chapterId) async {
    final repository = ref.watch(hadithRepositoryProvider);

    var hadiths =
        await repository.getHadithsByChapterId(chapterId);

    if (hadiths.isEmpty) {
      await _ensureBukhariImported();

      hadiths =
          await repository.getHadithsByChapterId(chapterId);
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
