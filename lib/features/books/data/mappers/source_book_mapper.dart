
class SourceBookMapper {
  static Map<String, dynamic> map(
    Map<String, dynamic> source,
  ) {
    final arabic = source['arabic'];

    return {
      'id': source['id'],
      'name': arabic is Map
          ? arabic['title'] ?? 'صحيح البخاري'
          : 'صحيح البخاري',
      'author': arabic is Map
          ? arabic['author'] ?? 'الإمام محمد بن إسماعيل البخاري'
          : 'الإمام محمد بن إسماعيل البخاري',
      'source': 'AhmedBaset/hadith-json',
      'verified': false,
    };
  }
}
