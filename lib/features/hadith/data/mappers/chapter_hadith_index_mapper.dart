
class ChapterHadithIndexMapper {
  static Map<int, List<int>> build(
    List<Map<String, dynamic>> hadiths,
  ) {
    final index = <int, List<int>>{};

    for (final hadith in hadiths) {
      final chapterId = hadith['chapterId'];
      final hadithId = hadith['id'];

      if (chapterId is! int || hadithId is! int) {
        continue;
      }

      index.putIfAbsent(chapterId, () => []);
      index[chapterId]!.add(hadithId);
    }

    return index;
  }

  static List<int> getHadithIds(
    Map<int, List<int>> index,
    int chapterId,
  ) {
    return List<int>.unmodifiable(
      index[chapterId] ?? [],
    );
  }
}
