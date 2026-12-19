class HadithContent {
  final String id;
  final String hadithId;
  final String sectionId;
  final String title;
  final String content;
  final String sourceId;
  final String? author;
  final String? volume;
  final String? page;

  const HadithContent({
    required this.id,
    required this.hadithId,
    required this.sectionId,
    required this.title,
    required this.content,
    required this.sourceId,
    this.author,
    this.volume,
    this.page,
  });

  factory HadithContent.fromJson(Map<String, dynamic> json) {
    return HadithContent(
      id: json['id'] as String,
      hadithId: json['hadith_id'] as String,
      sectionId: json['section_id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      sourceId: json['source_id'] as String,
      author: json['author'] as String?,
      volume: json['volume'] as String?,
      page: json['page'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hadith_id': hadithId,
      'section_id': sectionId,
      'title': title,
      'content': content,
      'source_id': sourceId,
      'author': author,
      'volume': volume,
      'page': page,
    };
  }
}
