import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';

class NarratorSourceRepository {
  final DatabaseHelper _databaseHelper;

  NarratorSourceRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<Map<String, dynamic>?> getByHadithId(
    String hadithId,
  ) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'narrator_source_records',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return rows.first;
  }

  Future<List<Map<String, dynamic>>> getUnreviewed({
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await _databaseHelper.database;

    return db.query(
      'narrator_source_records',
      where: 'needs_review = ?',
      whereArgs: [1],
      orderBy: 'CAST(hadith_id AS INTEGER) ASC',
      limit: limit,
      offset: offset,
    );
  }

  Future<int> getUnreviewedCount() async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS total
      FROM narrator_source_records
      WHERE needs_review = 1
    ''');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> markReviewed(
    String hadithId,
  ) async {
    final db = await _databaseHelper.database;

    await db.update(
      'narrator_source_records',
      {
        'verified': 1,
        'needs_review': 0,
      },
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
    );
  }

  Future<void> markNeedsReview(
    String hadithId,
  ) async {
    final db = await _databaseHelper.database;

    await db.update(
      'narrator_source_records',
      {
        'verified': 0,
        'needs_review': 1,
      },
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
    );
  }
}
