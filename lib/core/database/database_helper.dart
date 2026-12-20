
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'bukhari_encyclopedia.db');

    _database = await openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: _onUpgrade,
    );

    return _database!;
  }

  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        book_order INTEGER NOT NULL,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE chapters (
        id TEXT PRIMARY KEY,
        book_id TEXT NOT NULL,
        name TEXT NOT NULL,
        chapter_order INTEGER NOT NULL,
        description TEXT,
        FOREIGN KEY (book_id) REFERENCES books(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE hadiths (
        id TEXT PRIMARY KEY,
        book_id TEXT NOT NULL,
        chapter_id TEXT NOT NULL,
        hadith_number INTEGER NOT NULL,
        sanad_intro TEXT,
        matn TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (book_id) REFERENCES books(id),
        FOREIGN KEY (chapter_id) REFERENCES chapters(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE narrators (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        lineage TEXT,
        kunyah TEXT,
        nickname TEXT,
        generation TEXT,
        country TEXT,
        death_date TEXT,
        biography TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE hadith_narrators (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hadith_id TEXT NOT NULL,
        narrator_id TEXT NOT NULL,
        connector_before TEXT,
        narrator_order INTEGER NOT NULL,
        FOREIGN KEY (hadith_id) REFERENCES hadiths(id),
        FOREIGN KEY (narrator_id) REFERENCES narrators(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE reference_sources (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT,
        publisher TEXT,
        publication_year TEXT,
        edition TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE narrator_criticisms (
        id TEXT PRIMARY KEY,
        narrator_id TEXT NOT NULL,
        scholar_name TEXT NOT NULL,
        statement TEXT NOT NULL,
        grade TEXT,
        source_id TEXT NOT NULL,
        volume TEXT,
        page TEXT,
        FOREIGN KEY (narrator_id) REFERENCES narrators(id),
        FOREIGN KEY (source_id) REFERENCES reference_sources(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE hadith_contents (
        id TEXT PRIMARY KEY,
        hadith_id TEXT NOT NULL,
        section_id TEXT NOT NULL,
        title TEXT,
        content TEXT NOT NULL,
        source_id TEXT NOT NULL,
        author TEXT,
        volume TEXT,
        page TEXT,
        FOREIGN KEY (hadith_id) REFERENCES hadiths(id),
        FOREIGN KEY (source_id) REFERENCES reference_sources(id)
      )
    ''');

    await _createUserTables(db);
    await _createIndexes(db);
  }

  Future<void> _createUserTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hadith_id TEXT NOT NULL UNIQUE,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (hadith_id)
          REFERENCES hadiths(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_chapters_book
      ON chapters(book_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hadiths_chapter
      ON hadiths(chapter_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hadith_narrators_hadith
      ON hadith_narrators(hadith_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hadith_contents_hadith
      ON hadith_contents(hadith_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_bookmarks_created
      ON bookmarks(created_at)
    ''');
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createUserTables(db);
      await _createIndexes(db);
    }
  }
}
