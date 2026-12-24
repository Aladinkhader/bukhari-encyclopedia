import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../references/data/repositories/reference_importer.dart';

class ScienceContentImporter {
  final DatabaseHelper _databaseHelper;
  final ReferenceImporter _referenceImporter;

  ScienceContentImporter({
    DatabaseHelper? databaseHelper,
    ReferenceImporter? referenceImporter,
  })  : _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance,
        _referenceImporter =
            referenceImporter ?? ReferenceImporter();

  Future<int> importContents() async {
    await _referenceImporter.importReferencesIfNeeded();

    final source = await rootBundle.loadString(
      'assets/data/science_contents.json',
    );

    final decoded = jsonDecode(source);

    if (decoded is! Map || decoded['items'] is! List) {
      throw const FormatException(
        'تنسيق ملف المحتوى العلمي غير صحيح.',
      );
    }

    final items = decoded['items'] as List;

    if (items.isEmpty) return 0;

    final db = await _databaseHelper.database;
    final batch = db.batch();

    for (final rawItem in items) {
      if (rawItem is! Map) {
        throw const FormatException(
          'يوجد سجل علمي بتنسيق غير صحيح.',
        );
      }

      final item = Map<String, dynamic>.from(rawItem);

      final id = item['id']?.toString().trim() ?? '';
      final hadithId =
          item['hadith_id']?.toString().trim() ?? '';
      final sectionId =
          item['section_id']?.toString().trim() ?? '';
      final title = item['title']?.toString().trim() ?? '';
      final content = item['text']?.toString().trim() ?? '';
      final sourceId =
          item['source_id']?.toString().trim() ?? '';

      if (id.isEmpty ||
          hadithId.isEmpty ||
          sectionId.isEmpty ||
          title.isEmpty ||
          content.isEmpty ||
          sourceId.isEmpty) {
        throw FormatException(
          'بيانات المادة العلمية غير مكتملة: $id',
        );
      }

      final hadithExists = await db.query(
        'hadiths',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [hadithId],
        limit: 1,
      );

      if (hadithExists.isEmpty) {
        throw FormatException(
          'الحديث غير موجود قبل إدخال المادة: $hadithId',
        );
      }

      final referenceExists = await db.query(
        'reference_sources',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [sourceId],
        limit: 1,
      );

      if (referenceExists.isEmpty) {
        throw FormatException(
          'المرجع غير مسجل: $sourceId',
        );
      }

      batch.insert(
        'hadith_contents',
        {
          'id': id,
          'hadith_id': hadithId,
          'section_id': sectionId,
          'title': title,
          'content': content,
          'source_id': sourceId,
          'author': item['author']?.toString(),
          'volume': item['volume']?.toString(),
          'page': item['source_page']?.toString(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);

    return items.length;
  }
}
