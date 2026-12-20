
class SourceHadithMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final english = source['english'];

    return {
      'id': source['id'],
      'book_id': source['bookId'],
      'chapter_id': source['chapterId'],
      'arabic': source['arabic'] ?? '',
      'english_narrator': english is Map
          ? english['narrator'] ?? ''
          : '',
      'english_text': english is Map
          ? english['text'] ?? ''
          : '',
      'source': 'AhmedBaset/hadith-json',
      'verified': false,
    };
  }

  static List<Map<String, dynamic>> mapList(
    List<dynamic> items,
  ) {
    return items
        .whereType<Map<String, dynamic>>()
        .map(map)
        .toList();
  }
}
