class SourceNarratorMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> hadith,
  ) {
    final english = hadith['english'];

    return {
      'hadith_id': hadith['id'].toString(),
      'source_text': hadith['arabic']?.toString() ?? '',
      'english_narrator': english is Map
          ? english['narrator']?.toString() ?? ''
          : '',
      'verified': 0,
      'needs_review': 1,
    };
  }

  static List<Map<String, dynamic>> mapList(
    List<dynamic> hadiths,
  ) {
    return hadiths
        .whereType<Map>()
        .map((item) => map(Map<String, dynamic>.from(item)))
        .toList();
  }
}
