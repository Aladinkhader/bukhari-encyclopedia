
class Book {
  final String id;
  final String name;
  final int order;
  final String? description;

  const Book({
    required this.id,
    required this.name,
    required this.order,
    this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'].toString(),
      name: json['name'] as String,
      order: (json['book_order'] ?? json['order'] ?? 1) as int,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'book_order': order,
      'description': description,
    };
  }
}
