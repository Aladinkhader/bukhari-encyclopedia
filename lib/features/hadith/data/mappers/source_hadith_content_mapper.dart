
class SourceHadithContentMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final english = source['english'];

    return {
      'hadith_id': source['id'],
      'arabic_text': source['arabic'] ?? '',
      'english_text': english is Map
          ? english['text'] ?? ''
          : '',
      'english_narrator': english is Map
          ? english['narrator'] ?? ''
          : '',
      'source_name': 'AhmedBaset/hadith-json',
      'source_version': 'v1.2.0',
      'content_type': 'matn',
      'verified': false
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
