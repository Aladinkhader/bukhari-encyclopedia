
class SearchResult {
  final int id;
  final String title;
  final String snippet;
  final String type;
  final int? parentId;

  const SearchResult({
    required this.id,
    required this.title,
    required this.snippet,
    required this.type,
    this.parentId,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      snippet: json['snippet'] as String? ?? '',
      type: json['type'] as String? ?? 'hadith',
      parentId: json['parent_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'snippet': snippet,
      'type': type,
      'parent_id': parentId,
    };
  }
}
