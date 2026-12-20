
class ChapterIntegrityValidator {
  static List<String> validate(
    List<Map<String, dynamic>> chapters,
  ) {
    final errors = <String>[];
    final ids = <int>{};

    for (var i = 0; i < chapters.length; i++) {
      final chapter = chapters[i];
      final id = chapter['id'];

      if (id is! int || id <= 0) {
        errors.add('الباب رقم $i: معرّف غير صحيح');
        continue;
      }

      if (!ids.add(id)) {
        errors.add('معرّف الباب مكرر: $id');
      }

      if (chapter['book_id'] is! int) {
        errors.add('الباب $id: معرّف الكتاب مفقود');
      }

      if (chapter['name'] is! String ||
          (chapter['name'] as String).trim().isEmpty) {
        errors.add('الباب $id: الاسم مفقود');
      }
    }

    return errors;
  }
}
