import 'hadith_narrator.dart';

class Hadith {
  final String id;
  final String bookId;
  final String chapterId;
  final int hadithNumber;
  final String sanadIntro;
  final List<HadithNarrator> narrators;
  final String matn;
  final String? notes;

  const Hadith({
    required this.id,
    required this.bookId,
    required this.chapterId,
    required this.hadithNumber,
    required this.sanadIntro,
    required this.narrators,
    required this.matn,
    this.notes,
  });

  factory Hadith.fromJson(Map<String, dynamic> json) {
    return Hadith(
      id: json['id'] as String,
      bookId: json['book_id'] as String,
      chapterId: json['chapter_id'] as String,
      hadithNumber: json['hadith_number'] as int,
      sanadIntro: json['sanad_intro'] as String,
      narrators: (json['narrators'] as List<dynamic>)
          .map((item) => HadithNarrator.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList(),
      matn: json['matn'] as String,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter_id': chapterId,
      'hadith_number': hadithNumber,
      'sanad_intro': sanadIntro,
      'narrators': narrators.map((item) => item.toJson()).toList(),
      'matn': matn,
      'notes': notes,
    };
  }
}
