import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith_content.dart';

class HadithContentRepository {
  final DatabaseHelper _databaseHelper;

  HadithContentRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<HadithContent>> getContentByHadithId(
    String hadithId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadith_contents',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      orderBy: _contentOrderBy,
    );

    return result
        .map((item) => HadithContent.fromJson(item))
        .toList();
  }

  Future<List<HadithContent>> getContentBySection(
    String hadithId,
    String sectionId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadith_contents',
      where: 'hadith_id = ? AND section_id = ?',
      whereArgs: [hadithId, sectionId],
      orderBy: _contentOrderBy,
    );

    return result
        .map((item) => HadithContent.fromJson(item))
        .toList();
  }

  Future<void> insertContent(
    HadithContent content,
  ) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'hadith_contents',
      content.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertContents(
    List<HadithContent> contents,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final content in contents) {
      batch.insert(
        'hadith_contents',
        content.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  // ترتيب ثابت للمحتوى: الشرحان المعتمدان أولاً، ثم أي محتوى آخر.
  static const String _contentOrderBy = '''
    section_id ASC,
    CASE source_id
      WHEN 'hdith_book_34' THEN 1
      WHEN 'hdith_book_43' THEN 2
      ELSE 99
    END ASC,
    id ASC
  ''';
}
