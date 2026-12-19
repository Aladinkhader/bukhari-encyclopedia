
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/narrator_criticism_repository.dart';
import '../domain/models/narrator_criticism.dart';

final narratorCriticismRepositoryProvider =
    Provider<NarratorCriticismRepository>((ref) {
  return NarratorCriticismRepository();
});

final narratorCriticismsProvider =
    FutureProvider.family<List<NarratorCriticism>, String>(
  (ref, narratorId) async {
    final repository = ref.watch(
      narratorCriticismRepositoryProvider,
    );

    return repository.getCriticismsByNarratorId(narratorId);
  },
);
