import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/reference_importer.dart';
import '../data/repositories/reference_repository.dart';
import '../domain/models/reference_source.dart';

final referenceRepositoryProvider =
    Provider<ReferenceRepository>((ref) {
  return ReferenceRepository();
});

final referenceImporterProvider =
    Provider<ReferenceImporter>((ref) {
  return ReferenceImporter();
});

final referencesProvider =
    FutureProvider<List<ReferenceSource>>((ref) async {
  final importer = ref.watch(referenceImporterProvider);
  final repository = ref.watch(referenceRepositoryProvider);

  await importer.importReferencesIfNeeded();

  return repository.getAllReferences();
});

final referenceByIdProvider =
    FutureProvider.family<ReferenceSource?, String>(
  (ref, referenceId) async {
    final repository = ref.watch(referenceRepositoryProvider);
    return repository.getReferenceById(referenceId);
  },
);
