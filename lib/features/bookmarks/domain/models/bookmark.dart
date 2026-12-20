
class Bookmark {
  final int id;
  final String hadithId;
  final String? note;
  final DateTime createdAt;

  const Bookmark({
    required this.id,
    required this.hadithId,
    this.note,
    required this.createdAt,
  });

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: (map['id'] as num).toInt(),
      hadithId: map['hadith_id'].toString(),
      note: map['note'] as String?,
      createdAt: DateTime.parse(
        map['created_at'] as String,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hadith_id': hadithId,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Bookmark copyWith({
    int? id,
    String? hadithId,
    String? note,
    DateTime? createdAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      hadithId: hadithId ?? this.hadithId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
