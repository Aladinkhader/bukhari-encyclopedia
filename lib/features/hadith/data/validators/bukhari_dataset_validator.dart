
class BukhariDatasetValidator {
  static Map<String, dynamic> validate(
    List<Map<String, dynamic>> hadiths, {
    int? expectedCount,
  }) {
    final ids = <int>{};
    final errors = <String>[];
    var missingText = 0;

    for (final hadith in hadiths) {
      final id = hadith['id'];

      if (id is! int || !ids.add(id)) {
        errors.add('معرّف مفقود أو مكرر');
      }

      if (hadith['arabic'] is! String ||
          (hadith['arabic'] as String).trim().isEmpty) {
        missingText++;
      }
    }

    final countMatches = expectedCount == null ||
        hadiths.length == expectedCount;

    return {
      'received': hadiths.length,
      'unique': ids.length,
      'missing_text': missingText,
      'expected': expectedCount,
      'count_matches': countMatches,
      'valid': errors.isEmpty && missingText == 0,
      'errors': errors,
    };
  }
}
