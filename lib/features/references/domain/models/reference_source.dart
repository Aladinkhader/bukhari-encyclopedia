class ReferenceSource {
  final String id;
  final String title;
  final String author;
  final String? publisher;
  final String? publicationYear;
  final String? edition;
  final String? description;

  const ReferenceSource({
    required this.id,
    required this.title,
    required this.author,
    this.publisher,
    this.publicationYear,
    this.edition,
    this.description,
  });

  factory ReferenceSource.fromJson(Map<String, dynamic> json) {
    return ReferenceSource(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      publisher: json['publisher'] as String?,
      publicationYear: json['publication_year'] as String?,
      edition: json['edition'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'publisher': publisher,
      'publication_year': publicationYear,
      'edition': edition,
      'description': description,
    };
  }
}
