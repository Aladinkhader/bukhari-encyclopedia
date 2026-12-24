import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/sanad_candidate_repository.dart';

final sanadCandidateRepositoryProvider =
    Provider<SanadCandidateRepository>((ref) {
  return SanadCandidateRepository();
});

final sanadCandidatesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, hadithId) async {
    final repository = ref.watch(
      sanadCandidateRepositoryProvider,
    );

    return repository.getByHadithId(hadithId);
  },
);

final unreviewedSanadCandidatesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(
    sanadCandidateRepositoryProvider,
  );

  return repository.getUnreviewed();
});

final unreviewedSanadCandidatesCountProvider =
    FutureProvider<int>((ref) async {
  final repository = ref.watch(
    sanadCandidateRepositoryProvider,
  );

  return repository.getUnreviewedCount();
});
