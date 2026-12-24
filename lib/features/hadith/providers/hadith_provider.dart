
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    var hadiths = await repository.getHadithsByBookId(bookId);

    if (hadiths.isEmpty) {
      await _ensureBukhariImported();
      hadiths = await repository.getHadithsByBookId(bookId);
    }

    return hadiths;
  },
);

final hadithDetailsProvider =
    FutureProvider.family<Hadith?, String>(
  (ref, hadithId) async {
    final repository = ref.watch(hadithRepositoryProvider);
    var hadith = await repository.getHadithById(hadithId);

    if (hadith == null) {
      await _ensureBukhariImported();
      hadith = await repository.getHadithById(hadithId);
    }

    return hadith;
  },
);
