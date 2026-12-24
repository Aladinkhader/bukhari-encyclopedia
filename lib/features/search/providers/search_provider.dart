import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../hadith/data/services/bukhari_source_importer.dart';
import '../data/search_repository.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository();
});

Future<Map<String, int>>? _searchImportFuture;

Future<void> _ensureSearchData() async {
  _searchImportFuture ??= BukhariSourceImporter()
      .importRemote()
      .catchError((Object error) {
    _searchImportFuture = null;
    throw error;
  });

  await _searchImportFuture;
}

final searchProvider =
    FutureProvider.family<List<Map<String, Object?>>, String>(
  (ref, query) async {
    final repository = ref.watch(searchRepositoryProvider);

    var results = await repository.searchAll(query);

    if (results.isEmpty) {
      await _ensureSearchData();
      results = await repository.searchAll(query);
    }

    return results;
  },
);
