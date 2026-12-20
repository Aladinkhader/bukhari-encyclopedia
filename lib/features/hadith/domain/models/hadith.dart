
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
    final narratorData = json['narrators'];

    return Hadith(
      id: json['id'].toString(),
      bookId: json['book_id'].toString(),
      chapterId: json['chapter_id'].toString(),
      hadithNumber: int.tryParse(
            json['hadith_number'].toString(),
          ) ??
          0,
      sanadIntro: json['sanad_intro']?.toString() ?? '',
      narrators: narratorData is List
          ? narratorData
              .whereType<Map>()
              .map(
                (item) => HadithNarrator.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
      matn: json['matn']?.toString() ?? '',
      notes: json['notes']?.toString(),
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
