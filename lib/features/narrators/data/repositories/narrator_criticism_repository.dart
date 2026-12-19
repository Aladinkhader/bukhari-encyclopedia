
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/narrator_criticism.dart';

class NarratorCriticismRepository {
  final DatabaseHelper _databaseHelper;

  NarratorCriticismRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<NarratorCriticism>> getCriticismsByNarratorId(
    String narratorId,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'narrator_criticisms',
      where: 'narrator_id = ?',
      whereArgs: [narratorId],
      orderBy: 'scholar_name ASC',
    );

    return result
        .map((item) => NarratorCriticism.fromJson(item))
        .toList();
  }

  Future<void> insertCriticism(
    NarratorCriticism criticism,
  ) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'narrator_criticisms',
      criticism.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertCriticisms(
    List<NarratorCriticism> criticisms,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final criticism in criticisms) {
      batch.insert(
        'narrator_criticisms',
        criticism.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
