
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith.dart';

class HadithRepository {
  final DatabaseHelper _databaseHelper;

  HadithRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Hadith>> getHadithsByChapterId(
    String chapterId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'hadith_number ASC',
    );

    return result.map((item) => Hadith.fromJson(item)).toList();
  }

  Future<List<Hadith>> getHadithsByBookId(
    String bookId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'hadith_number ASC',
    );

    return result.map((item) => Hadith.fromJson(item)).toList();
  }

  Future<Hadith?> getHadithById(String id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Hadith.fromJson(result.first);
  }

  Future<void> insertHadith(Hadith hadith) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'hadiths',
      hadith.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertHadiths(List<Hadith> hadiths) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final hadith in hadiths) {
      batch.insert(
        'hadiths',
        hadith.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
