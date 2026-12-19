
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/narrator_repository.dart';
import '../domain/models/narrator.dart';

final narratorRepositoryProvider =
    Provider<NarratorRepository>((ref) {
  return NarratorRepository();
});

final narratorProvider =
    FutureProvider.family<Narrator?, String>(
  (ref, narratorId) async {
    final repository = ref.watch(narratorRepositoryProvider);
    return repository.getNarratorById(narratorId);
  },
);

final narratorSearchProvider =
    FutureProvider.family<List<Narrator>, String>(
  (ref, query) async {
    final repository = ref.watch(narratorRepositoryProvider);
    return repository.searchNarrators(query);
  },
);
