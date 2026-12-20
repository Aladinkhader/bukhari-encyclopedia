
class DatasetCompletenessValidator {
  static Map<String, dynamic> inspect(
    List<Map<String, dynamic>> hadiths,
  ) {
    final ids = <int>{};
    var duplicates = 0;
    var missingText = 0;
    var missingChapter = 0;

    for (final hadith in hadiths) {
      final id = hadith['id'];

      if (id is! int || !ids.add(id)) {
        duplicates++;
      }

      if (hadith['arabic'] is! String ||
          (hadith['arabic'] as String).trim().isEmpty) {
        missingText++;
      }

      if (hadith['chapterId'] is! int) {
        missingChapter++;
      }
    }

    return {
      'total_records': hadiths.length,
      'unique_records': ids.length,
      'duplicate_records': duplicates,
      'missing_text': missingText,
      'missing_chapter': missingChapter,
      'complete': duplicates == 0 &&
          missingText == 0 &&
          missingChapter == 0,
    };
  }
}
