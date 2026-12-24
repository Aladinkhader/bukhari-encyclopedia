import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';

class SanadCandidateRepository {
  final DatabaseHelper _databaseHelper;

  SanadCandidateRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> getByHadithId(
    String hadithId,
  ) async {
    final db = await _databaseHelper.database;

    return db.query(
      'sanad_candidates',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      orderBy: 'candidate_order ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getUnreviewed({
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await _databaseHelper.database;

    return db.query(
      'sanad_candidates',
      where: 'needs_review = ?',
      whereArgs: [1],
      orderBy: 'CAST(hadith_id AS INTEGER), candidate_order ASC',
      limit: limit,
      offset: offset,
    );
  }

  Future<int> getUnreviewedCount() async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS total
      FROM sanad_candidates
      WHERE needs_review = 1
    ''');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> markReviewed(int id) async {
    final db = await _databaseHelper.database;

    await db.update(
      'sanad_candidates',
      {
        'verified': 1,
        'needs_review': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markNeedsReview(int id) async {
    final db = await _databaseHelper.database;

    await db.update(
      'sanad_candidates',
      {
        'verified': 0,
        'needs_review': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteByHadithId(String hadithId) async {
    final db = await _databaseHelper.database;

    await db.delete(
      'sanad_candidates',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
    );
  }
}
