
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';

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
                receiveTimeout: const Duration(seconds: 180),
                responseType: ResponseType.plain,
              ),
            );

  Future<Map<String, int>> importHeadings() async {
    final response = await _dio.get<String>(sourceUrl);
    final sourceText = response.data;

    if (sourceText == null || sourceText.isEmpty) {
      throw const FormatException('ملف الأبواب فارغ');
    }

    final decoded = jsonDecode(sourceText);

    if (decoded is! List) {
      throw const FormatException('صيغة ملف الأبواب غير صحيحة');
    }

    final db = await DatabaseHelper.instance.database;

    final chapterRows = await db.query(
      'chapters',
      columns: ['id'],
    );

    final chapterIds = chapterRows
        .map((row) => row['id'].toString())
        .toSet();

    final hadithRows = await db.query(
      'hadiths',
      columns: ['id', 'sanad_intro', 'matn'],
    );

    final hadithTexts = <String, String>{};

    for (final row in hadithRows) {
      final id = row['id'].toString();
      final sanad = row['sanad_intro']?.toString() ?? '';
      final matn = row['matn']?.toString() ?? '';

      hadithTexts[id] = _normalizeArabic('$sanad $matn');
    }

    final headings = <String, Map<String, dynamic>>{};
    final links = <Map<String, dynamic>>[];

    final headingNumbers = <String, int>{};
    final hadithOrders = <String, int>{};

    var skipped = 0;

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
      final arabicText = item['Arabic_Text']?.toString() ?? '';

      final match = RegExp(
        r'bukhari:(\d+)',
        caseSensitive: false,
      ).firstMatch(reference);

      if (chapterNumber is! int ||
          title == null ||
          title.isEmpty ||
          !chapterIds.contains(chapterNumber.toString()) ||
          match == null ||
          arabicText.trim().isEmpty) {
        skipped++;
        continue;
      }

      final hadithId = match.group(1)!;
      final storedText = hadithTexts[hadithId];

      if (storedText == null ||
          storedText.isEmpty ||
          storedText != _normalizeArabic(arabicText)) {
        skipped++;
        continue;
      }

      final sectionId = chapterNumber.toString();
      final headingKey = '$sectionId|$title';

      if (!headings.containsKey(headingKey)) {
        final nextNumber =
            (headingNumbers[sectionId] ?? 0) + 1;

        headingNumbers[sectionId] = nextNumber;

        headings[headingKey] = {
          'id': 'meeatif_${sectionId}_${nextNumber}',
          'book_section_id': sectionId,
          'heading_number': nextNumber,
          'title': title,
          'source_id': sourceName,
          'verified': 0,
        };
      }

      final nextHadithOrder =
          (hadithOrders[headingKey] ?? 0) + 1;

      hadithOrders[headingKey] = nextHadithOrder;

      links.add({
        'heading_key': headingKey,
        'hadith_id': hadithId,
        'hadith_order': nextHadithOrder,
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
        final heading =
            headings[link['heading_key']]!;

        final insertedId = await txn.insert(
          'chapter_heading_hadiths',
          {
            'heading_id': heading['id'],
            'hadith_id': link['hadith_id'],
            'hadith_order': link['hadith_order'],
            'verified': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );

        if (insertedId != -1) {
          linked++;
        }
      }
    });

    return {
      'headings': headings.length,
      'linked_hadiths': linked,
      'skipped_records': skipped,
    };
  }

  String _normalizeArabic(String value) {
    return value
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(
          RegExp(r'[^\u0621-\u064A\u0660-\u0669\u06F0-\u06F9]'),
          '',
        );
  }
}
