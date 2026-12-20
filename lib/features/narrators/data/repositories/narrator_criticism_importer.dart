
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/services/encyclopedia_content_loader.dart';
import '../../../references/data/repositories/reference_importer.dart';

class NarratorCriticismImporter {
  final DatabaseHelper _databaseHelper;
  final EncyclopediaContentLoader _loader;
  final ReferenceImporter _referenceImporter;

  NarratorCriticismImporter({
    DatabaseHelper? databaseHelper,
    EncyclopediaContentLoader? loader,
    ReferenceImporter? referenceImporter,
  })  : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance,
        _loader = loader ?? EncyclopediaContentLoader(),
        _referenceImporter =
            referenceImporter ?? ReferenceImporter();

  Future<void> importIfNeeded() async {
    final Database db = await _databaseHelper.database;

    await _referenceImporter.importReferencesIfNeeded();

    final data = await _loader.loadNarratorCriticisms();
    if (data.isEmpty) return;

    final narratorRows = await db.query(
      'narrators',
      columns: ['id'],
    );

    final referenceRows = await db.query(
      'reference_sources',
      columns: ['id'],
    );

    final narratorIds =
        narratorRows.map((row) => row['id'].toString()).toSet();

    final referenceIds =
        referenceRows.map((row) => row['id'].toString()).toSet();

    final batch = db.batch();

    for (final item in data) {
      final id = item['id']?.toString() ?? '';
      final narratorId = item['narrator_id']?.toString() ?? '';
      final sourceId = item['source_id']?.toString() ?? '';
      final scholarName = item['scholar_name']?.toString() ?? '';
      final statement = item['statement']?.toString() ?? '';

      if (id.isEmpty ||
          narratorId.isEmpty ||
          sourceId.isEmpty ||
          scholarName.isEmpty ||
          statement.isEmpty ||
          !narratorIds.contains(narratorId) ||
          !referenceIds.contains(sourceId)) {
        continue;
      }

      batch.insert(
        'narrator_criticisms',
        {
          'id': id,
          'narrator_id': narratorId,
          'scholar_name': scholarName,
          'statement': statement,
          'grade': item['grade']?.toString(),
          'source_id': sourceId,
          'volume': item['volume']?.toString(),
          'page': item['page']?.toString(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }
}
