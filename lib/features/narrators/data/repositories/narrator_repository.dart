
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/narrator.dart';

class NarratorRepository {
  final DatabaseHelper _databaseHelper;

  NarratorRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<Narrator?> getNarratorById(String id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'narrators',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Narrator.fromJson(result.first);
  }

  Future<List<Narrator>> searchNarrators(String query) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'narrators',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
      limit: 100,
    );

    return result.map((item) => Narrator.fromJson(item)).toList();
  }

  Future<void> insertNarrator(Narrator narrator) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'narrators',
      narrator.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertNarrators(
    List<Narrator> narrators,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final narrator in narrators) {
      batch.insert(
        'narrators',
        narrator.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
