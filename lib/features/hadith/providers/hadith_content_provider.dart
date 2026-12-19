
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/hadith_content_repository.dart';
import '../domain/models/hadith_content.dart';

final hadithContentRepositoryProvider =
    Provider<HadithContentRepository>((ref) {
  return HadithContentRepository();
});

final hadithContentsProvider =
    FutureProvider.family<List<HadithContent>, String>(
  (ref, hadithId) async {
    final repository = ref.watch(
      hadithContentRepositoryProvider,
    );

    return repository.getContentByHadithId(hadithId);
  },
);

final hadithSectionContentProvider = FutureProvider.family<
    List<HadithContent>,
    ({String hadithId, String sectionId})>(
  (ref, params) async {
    final repository = ref.watch(
      hadithContentRepositoryProvider,
    );

    return repository.getContentBySection(
      params.hadithId,
      params.sectionId,
    );
  },
);
