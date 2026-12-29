import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';

class ChapterHeading {
  final String id;
  final String bookSectionId;
  final int headingNumber;
  final String title;
  final String? sourceId;
  final bool verified;

  const ChapterHeading({
    required this.id,
    required this.bookSectionId,
    required this.headingNumber,
    required this.title,
    this.sourceId,
    this.verified = false,
  });

  factory ChapterHeading.fromMap(Map<String, dynamic> map) {
    return ChapterHeading(
      id: map['id'].toString(),
      bookSectionId: map['book_section_id'].toString(),
      headingNumber: (map['heading_number'] as num).toInt(),
      title: map['title'].toString(),
      sourceId: map['source_id']?.toString(),
      verified: (map['verified'] as num? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_section_id': bookSectionId,
      'heading_number': headingNumber,
      'title': title,
      'source_id': sourceId,
      'verified': verified ? 1 : 0,
    };
  }
}

class ChapterHeadingRepository {
  final DatabaseHelper _databaseHelper;

  ChapterHeadingRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<ChapterHeading>> getByBookSection(
    String bookSectionId,
  ) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'chapter_headings',
      where: 'book_section_id = ?',
      whereArgs: [bookSectionId],
      orderBy: 'heading_number ASC',
    );

    return rows.map(ChapterHeading.fromMap).toList();
  }

  Future<ChapterHeading?> getById(String id) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'chapter_headings',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return ChapterHeading.fromMap(rows.first);
  }

  Future<void> insertHeadings(
    List<ChapterHeading> headings,
  ) async {
    if (headings.isEmpty) return;

    final db = await _databaseHelper.database;
    final batch = db.batch();

    for (final heading in headings) {
      batch.insert(
        'chapter_headings',
        heading.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> linkHadith({
    required String headingId,
    required String hadithId,
    int order = 1,
    bool verified = false,
  }) async {
    final db = await _databaseHelper.database;

    await db.insert(
      'chapter_heading_hadiths',
      {
        'heading_id': headingId,
        'hadith_id': hadithId,
        'hadith_order': order,
        'verified': verified ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getHadithIds(
    String headingId, {
    bool verifiedOnly = false,
  }) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'chapter_heading_hadiths',
      columns: ['hadith_id'],
      where: verifiedOnly
          ? 'heading_id = ? AND verified = 1'
          : 'heading_id = ?',
      whereArgs: [headingId],
      orderBy: 'hadith_order ASC',
    );

    return rows
        .map((row) => row['hadith_id'].toString())
        .toList();
  }

  Future<void> removeHadithLink({
    required String headingId,
    required String hadithId,
  }) async {
    final db = await _databaseHelper.database;

    await db.delete(
      'chapter_heading_hadiths',
      where: 'heading_id = ? AND hadith_id = ?',
      whereArgs: [headingId, hadithId],
    );
  }
}

final chapterHeadingRepositoryProvider =
    Provider<ChapterHeadingRepository>((ref) {
  return ChapterHeadingRepository();
});

final chapterHeadingsProvider =
    FutureProvider.family<List<ChapterHeading>, String>(
  (ref, bookSectionId) {
    return ref
        .watch(chapterHeadingRepositoryProvider)
        .getByBookSection(bookSectionId);
  },
);

final headingHadithIdsProvider =
    FutureProvider.family<List<String>, String>(
  (ref, headingId) {
    return ref
        .watch(chapterHeadingRepositoryProvider)
        .getHadithIds(headingId);
  },
);
