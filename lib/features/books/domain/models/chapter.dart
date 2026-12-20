
class Chapter {
  final String id;
  final String bookId;
  final String name;
  final int order;
  final String? description;

  const Chapter({
    required this.id,
    required this.bookId,
    required this.name,
    required this.order,
    this.description,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'].toString(),
      bookId: json['book_id'].toString(),
      name: json['name'] as String,
      order: (json['chapter_order'] ?? json['order'] ?? 1) as int,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'name': name,
      'chapter_order': order,
      'description': description,
    };
  }
}
