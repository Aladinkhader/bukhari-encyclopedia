
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/narrator_criticism_importer.dart';
import '../data/repositories/narrator_criticism_repository.dart';
import '../domain/models/narrator_criticism.dart';

final narratorCriticismImporterProvider =
    Provider<NarratorCriticismImporter>((ref) {
  return NarratorCriticismImporter();
});

final narratorCriticismRepositoryProvider =
    Provider<NarratorCriticismRepository>((ref) {
  return NarratorCriticismRepository();
});

final narratorCriticismsProvider =
    FutureProvider.family<List<NarratorCriticism>, String>(
  (ref, narratorId) async {
    final importer = ref.watch(
      narratorCriticismImporterProvider,
    );

    await importer.importIfNeeded();

    final repository = ref.watch(
      narratorCriticismRepositoryProvider,
    );

    return repository.getCriticismsByNarratorId(narratorId);
  },
);
