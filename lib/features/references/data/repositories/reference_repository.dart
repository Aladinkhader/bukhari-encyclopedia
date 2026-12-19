
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/reference_source.dart';

class ReferenceRepository {
  final DatabaseHelper _databaseHelper;

  ReferenceRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<ReferenceSource>> getAllReferences() async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'reference_sources',
      orderBy: 'title ASC',
    );

    return result
        .map((item) => ReferenceSource.fromJson(item))
        .toList();
  }

  Future<ReferenceSource?> getReferenceById(
    String id,
  ) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'reference_sources',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return ReferenceSource.fromJson(result.first);
  }

  Future<void> insertReference(
    ReferenceSource reference,
  ) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'reference_sources',
      reference.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertReferences(
    List<ReferenceSource> references,
  ) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final reference in references) {
      batch.insert(
        'reference_sources',
        reference.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
