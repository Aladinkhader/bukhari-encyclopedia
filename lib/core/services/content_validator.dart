
class ContentValidator {
  ContentValidator._();

  static List<String> validateBooks(
    List<Map<String, dynamic>> books,
  ) {
    final errors = <String>[];
    final ids = <int>{};

    for (var i = 0; i < books.length; i++) {
      final book = books[i];
      final id = book['id'];
      final name = book['name'];

      if (id is! int || id <= 0) {
        errors.add('الكتاب رقم ${i + 1}: رقم التعريف غير صحيح');
      } else if (!ids.add(id)) {
        errors.add('رقم الكتاب مكرر: $id');
      }

      if (name is! String || name.trim().isEmpty) {
        errors.add('الكتاب رقم ${i + 1}: الاسم مفقود');
      }
    }

    return errors;
  }

  static List<String> validateChapters(
    List<Map<String, dynamic>> chapters,
    Set<int> bookIds,
  ) {
    final errors = <String>[];
    final ids = <int>{};

    for (var i = 0; i < chapters.length; i++) {
      final chapter = chapters[i];
      final id = chapter['id'];
      final bookId = chapter['book_id'];
      final name = chapter['name'];

      if (id is! int || id <= 0) {
        errors.add('الباب رقم ${i + 1}: رقم التعريف غير صحيح');
      } else if (!ids.add(id)) {
        errors.add('رقم الباب مكرر: $id');
      }

      if (bookId is! int || !bookIds.contains(bookId)) {
        errors.add('الباب رقم ${i + 1}: الكتاب المرتبط غير موجود');
      }

      if (name is! String || name.trim().isEmpty) {
        errors.add('الباب رقم ${i + 1}: الاسم مفقود');
      }
    }

    return errors;
  }

  static List<String> validateHadiths(
    List<Map<String, dynamic>> hadiths,
    Set<int> chapterIds,
  ) {
    final errors = <String>[];
    final ids = <int>{};

    for (var i = 0; i < hadiths.length; i++) {
      final hadith = hadiths[i];
      final id = hadith['id'];
      final chapterId = hadith['chapter_id'];
      final text = hadith['matn'];

      if (id is! int || id <= 0) {
        errors.add('الحديث رقم ${i + 1}: رقم التعريف غير صحيح');
      } else if (!ids.add(id)) {
        errors.add('رقم الحديث مكرر: $id');
      }

      if (chapterId is! int || !chapterIds.contains(chapterId)) {
        errors.add('الحديث رقم ${i + 1}: الباب المرتبط غير موجود');
      }

      if (text is! String || text.trim().isEmpty) {
        errors.add('الحديث رقم ${i + 1}: المتن مفقود');
      }
    }

    return errors;
  }
}
