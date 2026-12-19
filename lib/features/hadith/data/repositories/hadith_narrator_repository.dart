
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith_narrator.dart';

class HadithNarratorRepository {
  final DatabaseHelper _databaseHelper;

  HadithNarratorRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<HadithNarrator>> getNarratorsByHadithId(
    String hadithId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'hadith_narrators',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      orderBy: 'narrator_order ASC',
    );

    return result
        .map((item) => HadithNarrator.fromJson(item))
        .toList();
  }

  Future<void> insertNarratorLink(
    HadithNarrator narrator,
  ) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'hadith_narrators',
      narrator.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertNarratorLinks(
    List<HadithNarrator> narrators,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final narrator in narrators) {
      batch.insert(
        'hadith_narrators',
        narrator.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
