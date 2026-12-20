
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/services/encyclopedia_content_loader.dart';
import '../../domain/models/reference_source.dart';

class ReferenceImporter {
  final DatabaseHelper _databaseHelper;
  final EncyclopediaContentLoader _loader;

  ReferenceImporter({
    DatabaseHelper? databaseHelper,
    EncyclopediaContentLoader? loader,
  })  : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance,
        _loader = loader ?? EncyclopediaContentLoader();

  Future<void> importReferencesIfNeeded() async {
    final Database db = await _databaseHelper.database;

    final count = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM reference_sources',
          ),
        ) ??
        0;

    if (count > 0) return;

    final data = await _loader.loadReferences();
    if (data.isEmpty) return;

    final batch = db.batch();

    for (final item in data) {
      final reference = ReferenceSource.fromJson(item);

      if (reference.id.isEmpty || reference.title.isEmpty) {
        continue;
      }

      batch.insert(
        'reference_sources',
        reference.toJson(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }
}
