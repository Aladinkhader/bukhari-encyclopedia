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
      version: 8,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );

    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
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

    await _createChapterHeadingsTable(db);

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

    await _createChapterHeadingHadithsTable(db);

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

    await _createNarratorSourceRecordsTable(db);
    await _createSanadCandidatesTable(db);

    await db.execute('''
      CREATE TABLE reference_sources (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT,
        publisher TEXT,
        publication_year TEXT,
        edition TEXT,
        description TEXT,
        url TEXT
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

    await _createBookmarksTable(db);
  }

  Future<void> _createChapterHeadingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS chapter_headings (
        id TEXT PRIMARY KEY,
        book_section_id TEXT NOT NULL,
        heading_number INTEGER NOT NULL,
        title TEXT NOT NULL,
        source_id TEXT,
        verified INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (book_section_id) REFERENCES chapters(id)
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_chapter_headings_section
      ON chapter_headings(book_section_id, heading_number)
    ''');
  }

  Future<void> _createChapterHeadingHadithsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS chapter_heading_hadiths (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        heading_id TEXT NOT NULL,
        hadith_id TEXT NOT NULL,
        hadith_order INTEGER NOT NULL DEFAULT 1,
        verified INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (heading_id) REFERENCES chapter_headings(id)
          ON DELETE CASCADE,
        FOREIGN KEY (hadith_id) REFERENCES hadiths(id)
          ON DELETE CASCADE,
        UNIQUE (heading_id, hadith_id)
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_heading_hadiths_heading
      ON chapter_heading_hadiths(heading_id, hadith_order)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_heading_hadiths_hadith
      ON chapter_heading_hadiths(hadith_id)
    ''');
  }

  Future<void> _createNarratorSourceRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS narrator_source_records (
        hadith_id TEXT PRIMARY KEY,
        source_text TEXT NOT NULL,
        english_narrator TEXT,
        verified INTEGER NOT NULL DEFAULT 0,
        needs_review INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (hadith_id) REFERENCES hadiths(id)
      )
    ''');
  }

  Future<void> _createSanadCandidatesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sanad_candidates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hadith_id TEXT NOT NULL,
        candidate_name TEXT NOT NULL,
        connector_before TEXT,
        candidate_order INTEGER NOT NULL,
        verified INTEGER NOT NULL DEFAULT 0,
        needs_review INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (hadith_id) REFERENCES hadiths(id)
      )
    ''');
  }

  Future<void> _createBookmarksTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hadith_id TEXT NOT NULL UNIQUE,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createBookmarksTable(db);
    } else if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE bookmarks_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          hadith_id TEXT NOT NULL UNIQUE,
          note TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        INSERT INTO bookmarks_new (id, hadith_id, note, created_at)
        SELECT id, CAST(hadith_id AS TEXT), note, created_at
        FROM bookmarks
      ''');

      await db.execute('DROP TABLE bookmarks');
      await db.execute(
        'ALTER TABLE bookmarks_new RENAME TO bookmarks',
      );
    }

    if (oldVersion < 4) {
      await _createNarratorSourceRecordsTable(db);
    }

    if (oldVersion < 5) {
      await _createSanadCandidatesTable(db);
    }

    if (oldVersion < 6) {
      await db.execute(
        'ALTER TABLE reference_sources ADD COLUMN url TEXT',
      );
    }

    if (oldVersion < 7) {
      await _createChapterHeadingsTable(db);
    }

    if (oldVersion < 8) {
      await _createChapterHeadingHadithsTable(db);
    }
  }
}
