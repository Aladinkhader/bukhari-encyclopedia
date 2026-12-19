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
      id: json['id'] as String,
      name: json['name'] as String,
      order: json['order'] as int,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'order': order,
      'description': description,
    };
  }
}
