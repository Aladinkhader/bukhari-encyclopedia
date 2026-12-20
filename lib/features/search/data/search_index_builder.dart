
import 'arabic_search_normalizer.dart';

class SearchIndexBuilder {
  final Map<String, List<int>> _index = {};

  void build(List<Map<String, dynamic>> records) {
    _index.clear();

    for (final record in records) {
      final id = record['id'];
      if (id is! int) continue;

      final text = [
        record['name'],
        record['title'],
        record['arabic'],
        record['matn'],
        record['text'],
      ].whereType<String>().join(' ');

      final normalized = ArabicSearchNormalizer.normalize(text);

      for (final word in normalized.split(' ')) {
        if (word.isEmpty) continue;
        _index.putIfAbsent(word, () => []);
        if (!_index[word]!.contains(id)) {
          _index[word]!.add(id);
        }
      }
    }
  }

  List<int> search(String query) {
    final words = ArabicSearchNormalizer.normalize(query)
        .split(' ')
        .where((word) => word.isNotEmpty);

    if (words.isEmpty) return [];

    Set<int>? result;

    for (final word in words) {
      final matches = <int>{};

      for (final entry in _index.entries) {
        if (entry.key.contains(word)) {
          matches.addAll(entry.value);
        }
      }

      result = result == null
          ? matches
          : result.intersection(matches);
    }

    return result?.toList() ?? [];
  }
}
