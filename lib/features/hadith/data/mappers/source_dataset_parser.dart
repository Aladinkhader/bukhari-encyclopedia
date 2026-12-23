
import 'dart:convert';

class SourceDatasetParser {
  static List<Map<String, dynamic>> parse(String jsonText) {
    final decoded = jsonDecode(jsonText);

    // يقبل قائمة الأحاديث أو ملف المصدر الكامل.
    final List<dynamic> records;

    if (decoded is List) {
      records = decoded;
    } else if (decoded is Map && decoded['hadiths'] is List) {
      records = decoded['hadiths'] as List;
    } else {
      throw const FormatException(
        'تنسيق ملف الأحاديث غير صحيح',
      );
    }

    final result = <Map<String, dynamic>>[];

    for (final item in records) {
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
        'idInBook': hadith['idInBook'],
        'chapterId': hadith['chapterId'],
        'bookId': hadith['bookId'],
        'arabic': hadith['arabic'],
        'english': {
          'narrator': english['narrator']?.toString() ?? '',
          'text': english['text']?.toString() ?? '',
        },
      });
    }

    return result;
  }
}
