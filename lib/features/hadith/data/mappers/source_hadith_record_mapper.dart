
class SourceHadithRecordMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final english = source['english'];

    return {
      'id': source['id'],
      'book_id': source['bookId'],
      'chapter_id': source['chapterId'],
      'hadith_number': source['idInBook'] ?? source['id'],
      'sanad_intro': '',
      'narrators': [],
      'matn': source['arabic'] ?? '',
      'notes': null,
      'english_narrator': english is Map
          ? english['narrator']?.toString() ?? ''
          : '',
      'english_text': english is Map
          ? english['text']?.toString() ?? ''
          : '',
      'source': 'AhmedBaset/hadith-json',
      'source_version': 'v1.2.0',
    };
  }
}
