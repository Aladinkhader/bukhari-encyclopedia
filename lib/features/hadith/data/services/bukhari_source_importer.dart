
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../books/domain/models/book.dart';
import '../../../books/domain/models/chapter.dart';
import '../mappers/source_dataset_parser.dart';
import '../mappers/source_hadith_record_mapper.dart';
import '../../domain/models/hadith.dart';
import '../validators/hadith_integrity_validator.dart';

class BukhariSourceImporter {
  Future<Map<String, int>> importLocal() async {
    final jsonText = await rootBundle.loadString(
      'assets/data/bukhari_source.json',
    );

    final decoded = jsonDecode(jsonText);

    if (decoded is! Map ||
        decoded['chapters'] is! List ||
        decoded['hadiths'] is! List) {
      throw const FormatException(
        'ملف مصدر البخاري غير مكتمل',
      );
    }

    final metadata = decoded['metadata'];
    final bookId = decoded['id'];

    if (bookId is! int) {
      throw const FormatException(
        'معرّف الكتاب غير صحيح',
      );
    }

    final arabicMetadata =
        metadata is Map ? metadata['arabic'] : null;

    final bookName = arabicMetadata is Map
        ? arabicMetadata['title']?.toString() ??
            'صحيح البخاري'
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
          'بيانات أحد الأبواب غير صحيحة',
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

    final expectedCount =
        metadata is Map ? metadata['length'] : null;

    if (expectedCount is int &&
        sourceHadiths.length != expectedCount) {
      throw FormatException(
        'عدد الأحاديث غير مكتمل: '
        '${sourceHadiths.length} من $expectedCount',
      );
    }

    if (chapters.isEmpty || sourceHadiths.isEmpty) {
      throw const FormatException(
        'ملف المصدر لا يحتوي على بيانات كافية',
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

      await batch.commit(noResult: true);
    });

    return {
      'books': 1,
      'chapters': chapters.length,
      'hadiths': hadiths.length,
    };
  }
}
