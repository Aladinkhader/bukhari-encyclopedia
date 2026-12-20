
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../domain/models/bookmark.dart';

class BookmarkRepository {
  final DatabaseHelper _databaseHelper;

  BookmarkRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Bookmark>> getAll() async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'bookmarks',
      orderBy: 'created_at DESC',
    );

    return rows.map(Bookmark.fromMap).toList();
  }

  Future<Bookmark?> getByHadithId(String hadithId) async {
    final db = await _databaseHelper.database;

    final rows = await db.query(
      'bookmarks',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return Bookmark.fromMap(rows.first);
  }

  Future<bool> isBookmarked(String hadithId) async {
    return await getByHadithId(hadithId) != null;
  }

  Future<int> add({
    required String hadithId,
    String? note,
  }) async {
    final db = await _databaseHelper.database;

    final existing = await getByHadithId(hadithId);

    if (existing != null) {
      if (note != null) {
        await db.update(
          'bookmarks',
          {'note': note},
          where: 'hadith_id = ?',
          whereArgs: [hadithId],
        );
      }

      return existing.id;
    }

    return db.insert(
      'bookmarks',
      {
        'hadith_id': hadithId,
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<int> updateNote({
    required String hadithId,
    String? note,
  }) async {
    final db = await _databaseHelper.database;

    return db.update(
      'bookmarks',
      {'note': note},
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
    );
  }

  Future<int> remove(String hadithId) async {
    final db = await _databaseHelper.database;

    return db.delete(
      'bookmarks',
      where: 'hadith_id = ?',
      whereArgs: [hadithId],
    );
  }

  Future<int> clearAll() async {
    final db = await _databaseHelper.database;
    return db.delete('bookmarks');
  }
}
