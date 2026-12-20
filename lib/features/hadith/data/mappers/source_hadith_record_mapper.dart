
class SourceHadithRecordMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final english = source['english'];

    return {
      'id': source['id'],
      'book_id': source['bookId'],
      'chapter_id': source['chapterId'],
      'matn': source['arabic'] ?? '',
      'english_narrator': english is Map
          ? english['narrator'] ?? ''
          : '',
      'english_text': english is Map
          ? english['text'] ?? ''
          : '',
      'source': 'AhmedBaset/hadith-json',
      'source_version': 'v1.2.0',
    };
  }
}
