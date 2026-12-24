class ReferenceSource {
  final String id;
  final String title;
  final String author;
  final String? publisher;
  final String? publicationYear;
  final String? edition;
  final String? description;
  final String? url;

  const ReferenceSource({
    required this.id,
    required this.title,
    required this.author,
    this.publisher,
    this.publicationYear,
    this.edition,
    this.description,
    this.url,
  });

  factory ReferenceSource.fromJson(Map<String, dynamic> json) {
    String? readString(String key) {
      final value = json[key];
      return value == null ? null : value.toString();
    }

    return ReferenceSource(
      id: readString('id') ?? '',
      title: readString('title') ??
          readString('name') ??
          'مرجع غير معروف',
      author: readString('author') ?? 'غير محدد',
      publisher: readString('publisher'),
      publicationYear: readString('publication_year'),
      edition: readString('edition'),
      description: readString('description') ??
          readString('note') ??
          readString('type'),
      url: readString('url'),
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
      'url': url,
    };
  }
}
