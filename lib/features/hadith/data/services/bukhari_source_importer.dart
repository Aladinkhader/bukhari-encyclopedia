
import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/database/database_helper.dart';
import '../../../books/data/repositories/book_repository.dart';
import '../../../books/data/repositories/chapter_repository.dart';
import '../../../books/domain/models/book.dart';
import '../../../books/domain/models/chapter.dart';
import '../mappers/source_dataset_parser.dart';
import '../mappers/source_hadith_record_mapper.dart';
import '../repositories/hadith_repository.dart';
import '../../domain/models/hadith.dart';
import '../validators/hadith_integrity_validator.dart';

class BukhariSourceImporter {
  final BookRepository _bookRepository;
  final ChapterRepository _chapterRepository;
  final HadithRepository _hadithRepository;

  BukhariSourceImporter({
    BookRepository? bookRepository,
    ChapterRepository? chapterRepository,
    HadithRepository? hadithRepository,
  })  : _bookRepository = bookRepository ?? BookRepository(),
        _chapterRepository =
            chapterRepository ?? ChapterRepository(),
        _hadithRepository =
            hadithRepository ?? HadithRepository();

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
    final arabicMetadata =
        metadata is Map ? metadata['arabic'] : null;

    final bookId = decoded['id'];
    if (bookId is! int) {
      throw const FormatException('معرّف الكتاب غير صحيح');
    }

    final bookName = arabicMetadata is Map
        ? arabicMetadata['title']?.toString() ?? 'صحيح البخاري'
        : 'صحيح البخاري';

    final sourceChapters = decoded['chapters'] as List;
    final chapters = <Chapter>[];

    for (final item in sourceChapters) {
      if (item is! Map ||
          item['id'] is! int ||
          item['bookId'] is! int ||
          item['arabic'] is! String ||
          (item['arabic'] as String).trim().isEmpty) {
        throw const FormatException(
          'يوجد باب ببيانات ناقصة في المصدر',
        );
      }

      chapters.add(
        Chapter(
          id: item['id'].toString(),
          bookId: item['bookId'].toString(),
          name: item['arabic'].toString(),
          order: item['id'] as int,
          description: item['english']?.toString(),
        ),
      );
    }

    final sourceHadiths = SourceDatasetParser.parse(jsonText);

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

    final chapterIds = chapters.map((item) => item.id).toSet();

    for (final hadith in sourceHadiths) {
      if (!chapterIds.contains(hadith['chapterId'].toString())) {
        throw FormatException(
          'الباب غير موجود للحديث رقم ${hadith['id']}',
        );
      }
    }

    final errors = HadithIntegrityValidator.validate(
      sourceHadiths,
    );

    if (errors.isNotEmpty) {
      throw FormatException(
        'فشل فحص الأحاديث: ${errors.length} أخطاء',
      );
    }

    final hadiths = sourceHadiths
        .map(SourceHadithRecordMapper.map)
        .map(Hadith.fromJson)
        .toList();

    await _bookRepository.insertBook(
      Book(
        id: bookId.toString(),
        name: bookName,
        order: 1,
      ),
    );

    await _chapterRepository.insertChapters(chapters);
    await _hadithRepository.insertHadiths(hadiths);

    return {
      'books': 1,
      'chapters': chapters.length,
      'hadiths': hadiths.length,
    };
  }
}
