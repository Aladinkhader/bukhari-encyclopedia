
class BukhariChapterMapper {
  static Map<String, dynamic> map({
    required int id,
    required int bookId,
    required String title,
    required int order,
    String? source,
    String? sourceUrl,
  }) {
    return {
      'id': id,
      'book_id': bookId,
      'name': title.trim(),
      'order': order,
      'source': source ?? 'صحيح البخاري',
      'source_url': sourceUrl,
      'verified': source != null,
    };
  }

  static List<Map<String, dynamic>> sort(
    List<Map<String, dynamic>> chapters,
  ) {
    final result = List<Map<String, dynamic>>.from(chapters);

    result.sort((a, b) {
      final bookCompare =
          (a['book_id'] as int).compareTo(b['book_id'] as int);

      if (bookCompare != 0) return bookCompare;

      return (a['order'] as int).compareTo(b['order'] as int);
    });

    return result;
  }
}
