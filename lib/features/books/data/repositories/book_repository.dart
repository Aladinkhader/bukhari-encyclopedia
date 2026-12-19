
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/book.dart';

class BookRepository {
  final DatabaseHelper _databaseHelper;

  BookRepository({
    DatabaseHelper? databaseHelper,
  }) : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  Future<List<Book>> getAllBooks() async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'books',
      orderBy: 'book_order ASC',
    );

    return result.map((item) => Book.fromJson(item)).toList();
  }

  Future<Book?> getBookById(String id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Book.fromJson(result.first);
  }

  Future<void> insertBook(Book book) async {
    final Database db = await _databaseHelper.database;

    await db.insert(
      'books',
      book.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertBooks(List<Book> books) async {
    final Database db = await _databaseHelper.database;

    final batch = db.batch();

    for (final book in books) {
      batch.insert(
        'books',
        book.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
