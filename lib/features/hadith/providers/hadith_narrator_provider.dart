
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/hadith_narrator_repository.dart';
import '../domain/models/hadith_narrator.dart';

final hadithNarratorRepositoryProvider =
    Provider<HadithNarratorRepository>((ref) {
  return HadithNarratorRepository();
});

final hadithNarratorsProvider =
    FutureProvider.family<List<HadithNarrator>, String>(
  (ref, hadithId) async {
    final repository = ref.watch(
      hadithNarratorRepositoryProvider,
    );

    return repository.getNarratorsByHadithId(hadithId);
  },
);
