import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/hadith_narrator.dart';

class HadithRepository {
  final DatabaseHelper _databaseHelper;

  HadithRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<HadithNarrator>> _getNarrators(
    DatabaseExecutor db,
    String hadithId,
  ) async {
    final result = await db.rawQuery('''
      SELECT
        hn.narrator_id,
        n.name AS display_name,
        hn.connector_before,
        hn.narrator_order
      FROM hadith_narrators hn
      INNER JOIN narrators n
        ON n.id = hn.narrator_id
      WHERE hn.hadith_id = ?
      ORDER BY hn.narrator_order ASC
    ''', [hadithId]);

    return result.map((item) {
      return HadithNarrator(
        narratorId: item['narrator_id'] as String,
        displayName: item['display_name'] as String,
        connectorBefore:
            item['connector_before'] as String?,
        order: item['narrator_order'] as int,
      );
    }).toList();
  }

  Future<Hadith> _mapHadith(
    DatabaseExecutor db,
    Map<String, dynamic> item,
  ) async {
    final id = item['id'] as String;

    return Hadith(
      id: id,
      bookId: item['book_id'] as String,
      chapterId: item['chapter_id'] as String,
      hadithNumber: item['hadith_number'] as int,
      sanadIntro: item['sanad_intro'] as String? ?? '',
      narrators: await _getNarrators(db, id),
      matn: item['matn'] as String,
      notes: item['notes'] as String?,
    );
  }

  Future<Map<String, dynamic>?> getSourceNarratorRecord(
    String hadithId,
  ) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'narrator_source_records',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  Future<List<Map<String, dynamic>>> getSourceNarratorRecords() async {
    final db = await _databaseHelper.database;

    return db.query(
      'narrator_source_records',
      orderBy: 'hadith_id ASC',
    );
  }

  Future<List<Hadith>> getHadithsByChapterId(
    String chapterId,
  ) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'hadith_number ASC',
    );

    final hadiths = <Hadith>[];

    for (final item in result) {
      hadiths.add(await _mapHadith(db, item));
    }

    return hadiths;
  }

  Future<List<Hadith>> getHadithsByBookId(
    String bookId,
  ) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'hadith_number ASC',
    );

    final hadiths = <Hadith>[];

    for (final item in result) {
      hadiths.add(await _mapHadith(db, item));
    }

    return hadiths;
  }

  Future<Hadith?> getHadithById(String id) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'hadiths',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return _mapHadith(db, result.first);
  }

  Future<void> _insertHadith(
    DatabaseExecutor db,
    Hadith hadith,
  ) async {
    await db.delete(
      'hadith_narrators',
      where: 'hadith_id = ?',
      whereArgs: [hadith.id],
    );

    await db.insert(
      'hadiths',
      {
        'id': hadith.id,
        'book_id': hadith.bookId,
        'chapter_id': hadith.chapterId,
        'hadith_number': hadith.hadithNumber,
        'sanad_intro': hadith.sanadIntro,
        'matn': hadith.matn,
        'notes': hadith.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    for (final narrator in hadith.narrators) {
      await db.insert(
        'hadith_narrators',
        {
          'hadith_id': hadith.id,
          'narrator_id': narrator.narratorId,
          'connector_before': narrator.connectorBefore,
          'narrator_order': narrator.order,
        },
      );
    }
  }

  Future<void> insertHadith(Hadith hadith) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      await _insertHadith(txn, hadith);
    });
  }

  Future<void> insertHadiths(List<Hadith> hadiths) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      for (final hadith in hadiths) {
        await _insertHadith(txn, hadith);
      }
    });
  }
}
