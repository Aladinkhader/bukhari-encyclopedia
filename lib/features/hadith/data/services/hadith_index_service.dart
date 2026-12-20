
class HadithIndexService {
  final Map<int, Map<String, dynamic>> _byId = {};
  final Map<int, List<Map<String, dynamic>>> _byChapter = {};
  final Map<int, List<Map<String, dynamic>>> _byBook = {};

  void build(List<Map<String, dynamic>> hadiths) {
    _byId.clear();
    _byChapter.clear();
    _byBook.clear();

    for (final hadith in hadiths) {
      final id = hadith['id'];
      final chapterId = hadith['chapterId'];
      final bookId = hadith['bookId'];

      if (id is! int || chapterId is! int || bookId is! int) {
        continue;
      }

      _byId[id] = hadith;

      _byChapter.putIfAbsent(chapterId, () => []).add(hadith);
      _byBook.putIfAbsent(bookId, () => []).add(hadith);
    }
  }

  Map<String, dynamic>? getById(int id) => _byId[id];

  List<Map<String, dynamic>> getByChapter(int id) =>
      List.unmodifiable(_byChapter[id] ?? []);

  List<Map<String, dynamic>> getByBook(int id) =>
      List.unmodifiable(_byBook[id] ?? []);

  int get totalHadiths => _byId.length;
}
