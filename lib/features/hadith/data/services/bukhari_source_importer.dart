
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../books/domain/models/book.dart';
import '../../../books/domain/models/chapter.dart';
import '../../domain/models/hadith.dart';
import '../mappers/source_dataset_parser.dart';
import '../mappers/source_hadith_record_mapper.dart';
import '../mappers/source_narrator_mapper.dart';
import '../mappers/source_sanad_candidate_mapper.dart';
import '../validators/hadith_integrity_validator.dart';

class BukhariSourceImporter {
  static const String _sourceUrl =
      'https://raw.githubusercontent.com/AhmedBaset/'
      'hadith-json/v1.2.0/db/by_book/the_9_books/bukhari.json';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 25),
      receiveTimeout: const Duration(seconds: 90),
      responseType: ResponseType.plain,
    ),
  );

  Future<Map<String, int>> importRemote() async {
    final response = await _dio.get<String>(_sourceUrl);
    final jsonText = response.data;

    if (jsonText == null || jsonText.isEmpty) {
      throw const FormatException(
        'تعذر تحميل بيانات البخاري',
      );
    }

    final decoded = jsonDecode(jsonText);

    if (decoded is! Map ||
        decoded['chapters'] is! List ||
        decoded['hadiths'] is! List ||
        decoded['metadata'] is! Map) {
      throw const FormatException(
        'تنسيق مصدر البخاري غير صحيح',
      );
    }

    final bookId = decoded['id'];
    final metadata = decoded['metadata'];

    if (bookId is! int || metadata['length'] is! int) {
      throw const FormatException(
        'بيانات الكتاب غير مكتملة',
      );
    }

    final arabicMetadata = metadata['arabic'];
    final bookName = arabicMetadata is Map
        ? arabicMetadata['title']?.toString() ?? 'صحيح البخاري'
        : 'صحيح البخاري';

    final sourceChapters = decoded['chapters'] as List;
    final chapters = <Chapter>[];

    for (final item in sourceChapters) {
      if (item is! Map ||
          item['id'] is! int ||
          item['bookId'] != bookId ||
          item['arabic'] is! String ||
          (item['arabic'] as String).trim().isEmpty) {
        throw const FormatException(
          'بيانات أحد الكتب غير صحيحة',
        );
      }

      chapters.add(
        Chapter(
          id: item['id'].toString(),
          bookId: bookId.toString(),
          name: item['arabic'].toString(),
          order: item['id'] as int,
          description: item['english']?.toString(),
        ),
      );
    }

    final sourceHadiths =
        SourceDatasetParser.parse(jsonText);

    final expectedCount = metadata['length'] as int;

    if (sourceHadiths.length != expectedCount) {
      throw FormatException(
        'عدد الأحاديث غير مكتمل: '
        '${sourceHadiths.length} من $expectedCount',
      );
    }

    if (chapters.isEmpty || sourceHadiths.isEmpty) {
      throw const FormatException(
        'المصدر لا يحتوي على بيانات كافية',
      );
    }

    final chapterIds =
        chapters.map((item) => item.id).toSet();

    for (final hadith in sourceHadiths) {
      if (hadith['bookId'] != bookId ||
          !chapterIds.contains(
            hadith['chapterId'].toString(),
          )) {
        throw FormatException(
          'تصنيف الحديث رقم ${hadith['id']} غير صحيح',
        );
      }
    }

    final errors =
        HadithIntegrityValidator.validate(sourceHadiths);

    if (errors.isNotEmpty) {
      throw FormatException(
        'فشل فحص الأحاديث: ${errors.length} أخطاء',
      );
    }

    final hadiths = sourceHadiths
        .map(SourceHadithRecordMapper.map)
        .map(Hadith.fromJson)
        .toList();

    final sourceNarratorRecords =
        SourceNarratorMapper.mapList(sourceHadiths);

    final sanadCandidates =
        SourceSanadCandidateMapper.mapList(sourceHadiths);

    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      await txn.insert(
        'books',
        Book(
          id: bookId.toString(),
          name: bookName,
          order: 1,
        ).toJson(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      final batch = txn.batch();

      for (final chapter in chapters) {
        batch.insert(
          'chapters',
          chapter.toJson(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      for (final hadith in hadiths) {
        final row = hadith.toJson()
          ..remove('narrators');

        batch.insert(
          'hadiths',
          row,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      for (final record in sourceNarratorRecords) {
        batch.insert(
          'narrator_source_records',
          record,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final candidate in sanadCandidates) {
        batch.insert(
          'sanad_candidates',
          candidate,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      await batch.commit(noResult: true);
    });

    final bookRows = await db.query(
      'books',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [bookId.toString()],
    );

    final chapterRows = await db.query(
      'chapters',
      columns: ['id'],
      where: 'book_id = ?',
      whereArgs: [bookId.toString()],
    );

    final hadithRows = await db.query(
      'hadiths',
      columns: ['id'],
    );

    final narratorRows = await db.query(
      'narrator_source_records',
      columns: ['hadith_id'],
    );

    final candidateRows = await db.query(
      'sanad_candidates',
      columns: ['id'],
    );

    return {
      'books': bookRows.length,
      'chapters': chapterRows.length,
      'hadiths': hadithRows.length,
      'narrator_source_records': narratorRows.length,
      'sanad_candidates': candidateRows.length,
    };
  }
}
