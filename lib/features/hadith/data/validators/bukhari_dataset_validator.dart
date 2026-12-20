
class BukhariDatasetValidator {
  static const int expectedHadithCount = 7563;

  static Map<String, dynamic> validate(
    List<Map<String, dynamic>> hadiths,
  ) {
    final ids = <int>{};
    final errors = <String>[];

    for (final hadith in hadiths) {
      final id = hadith['id'];

      if (id is! int || !ids.add(id)) {
        errors.add('معرّف مفقود أو مكرر');
      }

      if (hadith['arabic'] is! String ||
          (hadith['arabic'] as String).trim().isEmpty) {
        errors.add('نص حديث مفقود');
      }
    }

    final countComplete = hadiths.length == expectedHadithCount;

    return {
      'expected': expectedHadithCount,
      'received': hadiths.length,
      'unique': ids.length,
      'missing_count': expectedHadithCount - ids.length,
      'count_complete': countComplete,
      'valid': countComplete && errors.isEmpty,
      'errors': errors,
    };
  }
}
