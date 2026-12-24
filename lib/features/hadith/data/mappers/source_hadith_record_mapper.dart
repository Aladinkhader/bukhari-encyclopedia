class SourceHadithRecordMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final english = source['english'];
    final arabic = source['arabic']?.toString() ?? '';

    final parts = _splitArabicText(arabic);

    return {
      'id': source['id'],
      'book_id': source['bookId'],
      'chapter_id': source['chapterId'],
      'hadith_number': source['idInBook'] ?? source['id'],
      'sanad_intro': parts['sanad'],
      'narrators': [],
      'matn': parts['matn'],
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

  static Map<String, String> _splitArabicText(
    String text,
  ) {
    final normalized = text.replaceAll('\r\n', '\n');
    final separator = normalized.indexOf('\n');

    if (separator <= 0) {
      return {
        'sanad': '',
        'matn': normalized.trim(),
      };
    }

    final sanad = normalized
        .substring(0, separator)
        .trim();

    var matn = normalized
        .substring(separator + 1)
        .trim();

    matn = matn.replaceFirst(RegExp(r'^["«]+'), '');
    matn = matn.replaceFirst(RegExp(r'["»]+$'), '');

    return {
      'sanad': sanad,
      'matn': matn.trim(),
    };
  }
}
