
import 'dart:convert';

class SourceDatasetParser {
  static List<Map<String, dynamic>> parse(String jsonText) {
    final decoded = jsonDecode(jsonText);

    if (decoded is! List) {
      throw const FormatException(
        'تنسيق ملف الأحاديث غير صحيح',
      );
    }

    final result = <Map<String, dynamic>>[];

    for (final item in decoded) {
      if (item is! Map) continue;

      final hadith = Map<String, dynamic>.from(item);
      final english = hadith['english'];

      if (hadith['id'] is! int ||
          hadith['chapterId'] is! int ||
          hadith['bookId'] is! int ||
          hadith['arabic'] is! String ||
          english is! Map) {
        continue;
      }

      result.add({
        'id': hadith['id'],
        'chapterId': hadith['chapterId'],
        'bookId': hadith['bookId'],
        'arabic': hadith['arabic'],
        'english': {
          'narrator': english['narrator'] ?? '',
          'text': english['text'] ?? '',
        },
      });
    }

    return result;
  }
}
