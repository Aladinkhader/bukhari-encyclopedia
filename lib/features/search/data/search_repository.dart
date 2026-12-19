
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';

class SearchRepository {
  final DatabaseHelper _databaseHelper;

  SearchRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Map<String, Object?>>> searchAll(
    String query,
  ) async {
    final text = query.trim();

    if (text.isEmpty) return [];

    final Database db = await _databaseHelper.database;
    final pattern = '%$text%';

    return db.rawQuery('''
      SELECT id, name AS title, description AS subtitle,
             'book' AS type
      FROM books
      WHERE name LIKE ?

      UNION ALL

      SELECT id, name AS title, description AS subtitle,
             'chapter' AS type
      FROM chapters
      WHERE name LIKE ?

      UNION ALL

      SELECT id, matn AS title, notes AS subtitle,
             'hadith' AS type
      FROM hadiths
      WHERE matn LIKE ?

      UNION ALL

      SELECT id, name AS title, biography AS subtitle,
             'narrator' AS type
      FROM narrators
      WHERE name LIKE ?

      LIMIT 100
    ''', [pattern, pattern, pattern, pattern]);
  }
}
