
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/search_repository.dart';

final searchRepositoryProvider =
    Provider<SearchRepository>((ref) {
  return SearchRepository();
});

final searchProvider =
    FutureProvider.family<List<Map<String, Object?>>, String>(
  (ref, query) async {
    final repository = ref.watch(searchRepositoryProvider);
    return repository.searchAll(query);
  },
);
