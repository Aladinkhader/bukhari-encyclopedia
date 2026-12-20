
class HadithIntegrityValidator {
  static List<String> validate(
    List<Map<String, dynamic>> hadiths,
  ) {
    final errors = <String>[];
    final ids = <int>{};

    for (var i = 0; i < hadiths.length; i++) {
      final item = hadiths[i];
      final id = item['id'];

      if (id is! int || id <= 0) {
        errors.add('الحديث رقم $i: معرّف غير صحيح');
        continue;
      }

      if (!ids.add(id)) {
        errors.add('معرّف مكرر: $id');
      }

      if (item['arabic'] is! String ||
          (item['arabic'] as String).trim().isEmpty) {
        errors.add('الحديث $id: النص العربي مفقود');
      }

      if (item['chapterId'] is! int ||
          item['bookId'] is! int) {
        errors.add('الحديث $id: بيانات التصنيف ناقصة');
      }
    }

    return errors;
  }
}
