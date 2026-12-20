
class SourceChapterMapper {
  static List<Map<String, dynamic>> map(
    List<dynamic> hadiths,
  ) {
    final chapters = <int, Map<String, dynamic>>{};

    for (final item in hadiths) {
      if (item is! Map) continue;

      final chapterId = item['chapterId'];
      final bookId = item['bookId'];
      final hadithId = item['id'];

      if (chapterId is! int ||
          bookId is! int ||
          hadithId is! int) {
        continue;
      }

      chapters.putIfAbsent(chapterId, () => {
        'id': chapterId,
        'book_id': bookId,
        'name': '',
        'hadith_ids': <int>[],
        'source': 'AhmedBaset/hadith-json',
      });

      (chapters[chapterId]!['hadith_ids'] as List<int>)
          .add(hadithId);
    }

    final result = chapters.values.toList()
      ..sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));

    return result;
  }
}
