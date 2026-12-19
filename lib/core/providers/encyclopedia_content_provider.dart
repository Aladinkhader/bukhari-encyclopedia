
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/encyclopedia_content_loader.dart';

class EncyclopediaContent {
  final List<Map<String, dynamic>> books;
  final List<Map<String, dynamic>> chapters;
  final List<Map<String, dynamic>> hadiths;
  final List<Map<String, dynamic>> narrators;
  final List<Map<String, dynamic>> hadithContents;
  final List<Map<String, dynamic>> references;
  final List<Map<String, dynamic>> narratorCriticisms;

  const EncyclopediaContent({
    required this.books,
    required this.chapters,
    required this.hadiths,
    required this.narrators,
    required this.hadithContents,
    required this.references,
    required this.narratorCriticisms,
  });
}

final encyclopediaContentLoaderProvider =
    Provider<EncyclopediaContentLoader>(
  (ref) => EncyclopediaContentLoader(),
);

final encyclopediaContentProvider =
    FutureProvider<EncyclopediaContent>((ref) async {
  final loader = ref.watch(encyclopediaContentLoaderProvider);

  final results = await Future.wait([
    loader.loadBooks(),
    loader.loadChapters(),
    loader.loadHadiths(),
    loader.loadNarrators(),
    loader.loadHadithContents(),
    loader.loadReferences(),
    loader.loadNarratorCriticisms(),
  ]);

  return EncyclopediaContent(
    books: results[0],
    chapters: results[1],
    hadiths: results[2],
    narrators: results[3],
    hadithContents: results[4],
    references: results[5],
    narratorCriticisms: results[6],
  );
});
