
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/reference_repository.dart';
import '../domain/models/reference_source.dart';

final referenceRepositoryProvider =
    Provider<ReferenceRepository>((ref) {
  return ReferenceRepository();
});

final referencesProvider =
    FutureProvider<List<ReferenceSource>>((ref) async {
  final repository = ref.watch(referenceRepositoryProvider);
  return repository.getAllReferences();
});

final referenceByIdProvider =
    FutureProvider.family<ReferenceSource?, String>(
  (ref, referenceId) async {
    final repository = ref.watch(referenceRepositoryProvider);
    return repository.getReferenceById(referenceId);
  },
);
