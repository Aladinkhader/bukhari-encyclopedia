
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/chapter.dart';

class ChapterRepository {
  final DatabaseHelper _databaseHelper;

  ChapterRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Chapter>> getChaptersByBookId(
    String bookId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'chapter_order ASC',
    );

    return result
        .map((item) => Chapter.fromJson(item))
        .toList();
  }

  Future<Chapter?> getChapterById(String id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'chapters',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Chapter.fromJson(result.first);
  }

  Future<void> insertChapter(Chapter chapter) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'chapters',
      chapter.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertChapters(
    List<Chapter> chapters,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final chapter in chapters) {
      batch.insert(
        'chapters',
        chapter.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
