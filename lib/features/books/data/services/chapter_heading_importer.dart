import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../providers/chapter_heading_provider.dart';

class ChapterHeadingImporter {
  static const String sourceUrl =
      'https://huggingface.co/datasets/meeAtif/'
      'hadith_datasets/resolve/main/'
      'Sahih%20al-Bukhari.json';

  static const String sourceName =
      'meeAtif/hadith_datasets - MIT';

  final Dio _dio;

  ChapterHeadingImporter({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 120),
                responseType: ResponseType.plain,
              ),
            );

  Future<Map<String, int>> importHeadings() async {
    final response = await _dio.get<String>(sourceUrl);
    final text = response.data;

    if (text == null || text.isEmpty) {
      throw const FormatException('ملف الأبواب فارغ');
    }

    final decoded = jsonDecode(text);

    if (decoded is! List) {
      throw const FormatException(
        'صيغة ملف الأبواب غير صحيحة',
      );
    }

    final db = await DatabaseHelper.instance.database;

    final existingChapters = await db.query(
      'chapters',
      columns: ['id'],
    );

    final chapterIds = existingChapters
        .map((row) => row['id'].toString())
        .toSet();

    final headings = <String, Map<String, dynamic>>{};
    final links = <Map<String, dynamic>>[];

    var skipped = 0;
    var sequence = 0;

    for (final item in decoded) {
      if (item is! Map) {
        skipped++;
        continue;
      }

      if (item['Book']?.toString().trim() !=
          'Sahih al-Bukhari') {
        continue;
      }

      final chapterNumber = item['Chapter_Number'];
      final title =
          item['Chapter_Title_Arabic']?.toString().trim();
      final reference = item['Reference']?.toString() ?? '';

      final match = RegExp(
        r'bukhari:(\d+)',
        caseSensitive: false,
      ).firstMatch(reference);

      if (chapterNumber is! int ||
          title == null ||
          title.isEmpty ||
          !chapterIds.contains(chapterNumber.toString()) ||
          match == null) {
        skipped++;
        continue;
      }

      final hadithId = match.group(1)!;

      final key = '$chapterNumber|$title';

      if (!headings.containsKey(key)) {
        sequence++;

        headings[key] = {
          'id': 'meeatif_$chapterNumber'
              '_${headings.length + 1}',
          'book_section_id': chapterNumber.toString(),
          'heading_number': sequence,
          'title': title,
          'source_id': sourceName,
          'verified': 0,
        };
      }

      links.add({
        'heading_key': key,
        'hadith_id': hadithId,
      });
    }

    var linked = 0;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (final heading in headings.values) {
        batch.insert(
          'chapter_headings',
          heading,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);

      for (final link in links) {
        final hadithRows = await txn.query(
          'hadiths',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [link['hadith_id']],
          limit: 1,
        );

        if (hadithRows.isEmpty) {
          skipped++;
          continue;
        }

        final heading = headings[link['heading_key']]!;
        final headingId = heading['id'].toString();

        await txn.insert(
          'chapter_heading_hadiths',
          {
            'heading_id': headingId,
            'hadith_id': link['hadith_id'],
            'hadith_order': 1,
            'verified': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );

        linked++;
      }
    });

    return {
      'headings': headings.length,
      'linked_hadiths': linked,
      'skipped_records': skipped,
    };
  }
}
