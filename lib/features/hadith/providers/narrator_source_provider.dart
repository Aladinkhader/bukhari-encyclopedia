import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/narrator_source_repository.dart';

final narratorSourceRepositoryProvider =
    Provider<NarratorSourceRepository>((ref) {
  return NarratorSourceRepository();
});

final narratorSourceRecordProvider =
    FutureProvider.family<Map<String, dynamic>?, String>(
  (ref, hadithId) async {
    final repository =
        ref.watch(narratorSourceRepositoryProvider);

    return repository.getByHadithId(hadithId);
  },
);

final unreviewedNarratorSourcesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository =
      ref.watch(narratorSourceRepositoryProvider);

  return repository.getUnreviewed();
});

final unreviewedNarratorSourcesCountProvider =
    FutureProvider<int>((ref) async {
  final repository =
      ref.watch(narratorSourceRepositoryProvider);

  return repository.getUnreviewedCount();
});
