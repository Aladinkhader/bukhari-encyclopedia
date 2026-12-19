
import 'dart:convert';

import 'package:flutter/services.dart';

import '../constants/content_paths.dart';

class EncyclopediaContentLoader {
  Future<List<Map<String, dynamic>>> loadBooks() =>
      _loadList(ContentPaths.books);

  Future<List<Map<String, dynamic>>> loadChapters() =>
      _loadList(ContentPaths.chapters);

  Future<List<Map<String, dynamic>>> loadHadiths() =>
      _loadList(ContentPaths.hadiths);

  Future<List<Map<String, dynamic>>> loadNarrators() =>
      _loadList(ContentPaths.narrators);

  Future<List<Map<String, dynamic>>> loadHadithContents() =>
      _loadList(ContentPaths.hadithContents);

  Future<List<Map<String, dynamic>>> loadReferences() =>
      _loadList(ContentPaths.references);

  Future<List<Map<String, dynamic>>> loadNarratorCriticisms() =>
      _loadList(ContentPaths.narratorCriticisms);

  Future<List<Map<String, dynamic>>> _loadList(String path) async {
    try {
      final source = await rootBundle.loadString(path);
      final decoded = jsonDecode(source);

      if (decoded is! List) {
        throw FormatException('المحتوى ليس قائمة: $path');
      }

      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (error) {
      throw Exception('تعذر تحميل $path: $error');
    }
  }
}
