
class SourceNarratorMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> hadith,
  ) {
    return {
      'hadith_id': hadith['id'],
      'source_text': hadith['arabic'] ?? '',
      'english_narrator':
          (hadith['english'] is Map)
              ? hadith['english']['narrator'] ?? ''
              : '',
      'narrators': <Map<String, dynamic>>[],
      'verified': false,
      'needs_review': true,
    };
  }

  static List<Map<String, dynamic>> mapList(
    List<dynamic> hadiths,
  ) {
    return hadiths
        .whereType<Map<String, dynamic>>()
        .map(map)
        .toList();
  }
}
