import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith.dart';

class RemoteScienceImporter {
  static const String _baseUrl = 'https://hdith.com/api/v1';
  static const int _maxCharsPerItem = 8000;
  static const int _fiqhPageSize = 100;
  static const int _fiqhMaxCharsPerItem = 4000;
  static const int _pageSize = 50;

  // لا يُسمح باستيراد الشروح إلا من هذين الكتابين.
  static const Map<String, String> _approvedCommentaries = {
    '34': 'فتح الباري شرح صحيح البخاري',
    '43': 'عمدة القاري شرح صحيح البخاري',
  };

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 45),
      headers: {'Accept': 'application/json'},
    ),
  );

  Future<int> importForHadith(Hadith hadith) async {
    final database = await DatabaseHelper.instance.database;
    final existing = await database.query(
      'hadith_contents',
      columns: ['source_id', 'section_id'],
      where: 'hadith_id = ?',
      whereArgs: [hadith.id],
    );

    final existingSources = existing
        .map((row) => row['source_id']?.toString())
        .whereType<String>()
        .toSet();

    final hasBothCommentaries =
        existingSources.contains('hdith_book_34') &&
            existingSources.contains('hdith_book_43');

    final hasLanguageContent = existing.any(
      (row) => row['section_id']?.toString() == '5',
    );

    if (hasBothCommentaries && hasLanguageContent) {
      return 0;
    }

    final phrase = _searchPhrase(hadith.matn);
    if (phrase.length < 20) return 0;

    final searchResponse = await _dio.get<Map<String, dynamic>>(
      '/hadiths/search',
      queryParameters: {
        'q': phrase,
        'book_id': 1,
        'mode': 'partial',
        'per_page': _pageSize,
      },
    );

    final results = searchResponse.data?['data'];
    if (results is! List) return 0;

    for (final raw in results) {
      if (raw is! Map) continue;

      final candidate = Map<String, dynamic>.from(raw);
      final book = _asMap(candidate['book']);

      if (book['id']?.toString() != '1') continue;

      final number = int.tryParse(
        candidate['number']?.toString() ?? '',
      );

      if (number != hadith.hadithNumber) continue;

      final apiId = candidate['id']?.toString() ?? '';
      if (apiId.isEmpty) continue;

      final detailResponse = await _dio.get<Map<String, dynamic>>(
        '/hadiths/$apiId',
        queryParameters: {'max_chars': _maxCharsPerItem},
      );

      final detail = _asMap(detailResponse.data?['data']);
      final remoteText = detail['text']?.toString() ?? '';

      if (detail['truncated'] == true ||
          !_matchesHadith(hadith.matn, remoteText)) {
        continue;
      }

      final languageImported = hasLanguageContent
          ? 0
          : await _importRareWords(
              hadithId: hadith.id,
              rareWords: detail['rare_words'],
            );

      final commentaryImported = hasBothCommentaries
          ? 0
          : await _importCommentaries(
              hadithId: hadith.id,
              apiHadithId: apiId,
            );

      return languageImported + commentaryImported;
    }

    return 0;
  }

  Future<int> _importRareWords({
    required String hadithId,
    required dynamic rareWords,
  }) async {
    if (rareWords is! List || rareWords.isEmpty) {
      return 0;
    }

    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'reference_sources',
      {
        'id': 'hdith_rare_words',
        'title': 'غريب الحديث وألفاظه',
        'author': 'الموسوعة الحديثية',
        'description': 'شرح الألفاظ الغريبة المرتبطة بالحديث',
        'url': 'https://hdith.com/api/v1/lexicon',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final batch = db.batch();
    var imported = 0;

    for (final raw in rareWords) {
      if (raw is! Map) continue;

      final item = Map<String, dynamic>.from(raw);
      final itemId = item['id']?.toString() ?? '';
      final title = (item['term'] ?? item['word'])
              ?.toString()
              .trim() ??
          '';
      final content = item['explanation']?.toString().trim() ?? '';

      if (itemId.isEmpty ||
          title.isEmpty ||
          content.isEmpty ||
          item['truncated'] == true) {
        continue;
      }

      batch.insert(
        'hadith_contents',
        {
          'id': 'hdith_rare_${hadithId}_$itemId',
          'hadith_id': hadithId,
          'section_id': '5',
          'title': title,
          'content': content,
          'source_id': 'hdith_rare_words',
          'author': 'الموسوعة الحديثية',
          'page': item['url']?.toString(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      imported++;
    }

    await batch.commit(noResult: true);
    return imported;
  }

  Future<Map<String, int>> importAllForOffline({
    void Function(int completed, int total, int imported)? onProgress,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final commentaryBefore = await _countSectionContents(db, '1');
    final languageBefore = await _countSectionContents(db, '5');
    final fiqhImported = await _importFiqhBenefits(db);
    final narratorImported = await _importNarratorChains(db);
    final rows = await db.query(
      'hadiths',
      columns: [
        'id',
        'book_id',
        'chapter_id',
        'hadith_number',
        'sanad_intro',
        'matn',
        'notes',
      ],
      orderBy: 'hadith_number ASC',
    );

    var completed = 0;
    var imported = 0;
    var skipped = 0;
    var failed = 0;

    for (final row in rows) {
      final hadith = Hadith.fromJson(row);

      try {
        final count = await importForHadith(hadith);
        if (count == 0) {
          skipped++;
        } else {
          imported += count;
        }
      } catch (_) {
        // يستمر التنزيل لبقية الأحاديث ويستأنف الناقص في المرة التالية.
        failed++;
      }

      completed++;
      onProgress?.call(completed, rows.length, imported);
    }

    final commentaryAfter = await _countSectionContents(db, '1');
    final languageAfter = await _countSectionContents(db, '5');

    return {
      'commentary_hadiths_checked': completed,
      'commentary_contents_imported':
          commentaryAfter - commentaryBefore,
      'commentary_hadiths_skipped': skipped,
      'commentary_hadiths_failed': failed,
      'fiqh_contents_imported': fiqhImported,
      'narrator_contents_imported': narratorImported,
      'language_contents_imported':
          languageAfter - languageBefore,
    };
  }

  Future<int> _countSectionContents(
    Database db,
    String sectionId,
  ) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM hadith_contents '
      'WHERE section_id = ?',
      [sectionId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> _importNarratorChains(Database db) async {
    final hadithRows = await db.query(
      'hadiths',
      columns: ['id', 'hadith_number'],
    );

    final localIdsByNumber = <int, String>{};
    for (final row in hadithRows) {
      final number = int.tryParse(
        row['hadith_number']?.toString() ?? '',
      );
      final id = row['id']?.toString() ?? '';

      if (number != null && id.isNotEmpty) {
        localIdsByNumber[number] = id;
      }
    }

    if (localIdsByNumber.isEmpty) return 0;

    await db.insert(
      'reference_sources',
      {
        'id': 'hdith_chains',
        'title': 'أسانيد ورواة صحيح البخاري',
        'author': 'الموسوعة الحديثية',
        'description':
            'سلاسل الرواة وبياناتهم المرتبطة بأحاديث صحيح البخاري',
        'url': 'https://hdith.com/api/v1/hadiths/batch',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final remoteByNumber = <int, String>{};
    var page = 1;

    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        '/books/1/chapters/1/hadiths',
        queryParameters: {
          'page': page,
          'per_page': 100,
        },
      );

      final items = response.data?['data'];
      if (items is! List || items.isEmpty) break;

      for (final raw in items) {
        if (raw is! Map) continue;

        final item = Map<String, dynamic>.from(raw);
        final number = int.tryParse(
          item['number']?.toString() ?? '',
        );
        final remoteId = item['id']?.toString() ?? '';

        if (number != null && remoteId.isNotEmpty) {
          remoteByNumber[number] = remoteId;
        }
      }

      final meta = _asMap(response.data?['meta']);
      final lastPage = int.tryParse(
        meta['last_page']?.toString() ?? '',
      );

      if (lastPage == null || page >= lastPage) break;
      page++;
    }

    final remoteIds = <String>[];
    final localIdsByRemote = <String, String>{};

    for (final entry in localIdsByNumber.entries) {
      final remoteId = remoteByNumber[entry.key];
      if (remoteId == null) continue;

      remoteIds.add(remoteId);
      localIdsByRemote[remoteId] = entry.value;
    }

    var imported = 0;

    for (var start = 0; start < remoteIds.length; start += 50) {
      final end = start + 50 > remoteIds.length
          ? remoteIds.length
          : start + 50;
      final ids = remoteIds.sublist(start, end).join(',');

      final response = await _dio.get<Map<String, dynamic>>(
        '/hadiths/batch',
        queryParameters: {
          'ids': ids,
          'max_chars': 1000,
        },
      );

      final items = response.data?['data'];
      if (items is! List) continue;

      final batch = db.batch();

      for (final raw in items) {
        if (raw is! Map) continue;

        final item = Map<String, dynamic>.from(raw);
        final remoteId = item['id']?.toString() ?? '';
        final localHadithId = localIdsByRemote[remoteId];

        if (localHadithId == null) continue;

        final chains = item['chains'];
        if (chains is! List) continue;

        for (final chainRaw in chains) {
          if (chainRaw is! Map) continue;

          final chain = Map<String, dynamic>.from(chainRaw);
          final chainId = chain['id']?.toString() ?? 'unknown';
          final narrators = chain['narrators'];

          if (narrators is! List) continue;

          for (final narratorRaw in narrators) {
            if (narratorRaw is! Map) continue;

            final narrator = Map<String, dynamic>.from(narratorRaw);
            final narratorId = narrator['id']?.toString() ?? '';
            final name = narrator['name']?.toString().trim() ?? '';
            final grade =
                narrator['ibn_hajar_grade']?.toString().trim() ?? '';

            if (narratorId.isEmpty || name.isEmpty) continue;

            final content = grade.isEmpty
                ? 'الراوي: $name'
                : 'الراوي: $name\nتوثيق ابن حجر: $grade';

            batch.insert(
              'hadith_contents',
              {
                'id':
                    'hdith_chain_${localHadithId}_${chainId}_$narratorId',
                'hadith_id': localHadithId,
                'section_id': '4',
                'title': name,
                'content': content,
                'source_id': 'hdith_chains',
                'author': 'ابن حجر العسقلاني',
                'page': narrator['url']?.toString(),
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );

            imported++;
          }
        }
      }

      await batch.commit(noResult: true);
    }

    return imported;
  }

  Future<int> _importFiqhBenefits(Database db) async {
    final hadithRows = await db.query(
      'hadiths',
      columns: ['id', 'hadith_number'],
    );

    final hadithIdsByNumber = <int, String>{};
    for (final row in hadithRows) {
      final number = int.tryParse(
        row['hadith_number']?.toString() ?? '',
      );
      final id = row['id']?.toString() ?? '';

      if (number != null && id.isNotEmpty) {
        hadithIdsByNumber[number] = id;
      }
    }

    if (hadithIdsByNumber.isEmpty) return 0;

    await db.insert(
      'reference_sources',
      {
        'id': 'hdith_fawaid',
        'title': 'الفوائد الفقهية من موسوعة الحديث',
        'author': 'الموسوعة الحديثية',
        'description':
            'فوائد فقهية منقولة من المادة المرتبطة بالحديث في المصدر المنظم',
        'url': 'https://hdith.com/api/v1/fawaid',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    var page = 1;
    var imported = 0;

    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        '/fawaid',
        queryParameters: {
          'page': page,
          'per_page': _fiqhPageSize,
          // يجب ألا يتجاوز per_page × max_chars حد المصدر 500000.
          'max_chars': _fiqhMaxCharsPerItem,
        },
      );

      final items = response.data?['data'];
      if (items is! List || items.isEmpty) break;

      final batch = db.batch();

      for (final raw in items) {
        if (raw is! Map) continue;

        final item = Map<String, dynamic>.from(raw);
        final hadith = _asMap(item['hadith']);
        final number = int.tryParse(
          hadith['number']?.toString() ?? '',
        );
        final hadithId = number == null
            ? null
            : hadithIdsByNumber[number];
        final content = item['text']?.toString().trim() ?? '';
        final itemId = item['id']?.toString() ?? '';

        if (hadithId == null ||
            content.isEmpty ||
            itemId.isEmpty ||
            item['truncated'] == true) {
          continue;
        }

        batch.insert(
          'hadith_contents',
          {
            'id': 'hdith_faidah_$itemId',
            'hadith_id': hadithId,
            'section_id': '2',
            'title': 'فائدة فقهية',
            'content': content,
            'source_id': 'hdith_fawaid',
            'author': 'الموسوعة الحديثية',
            'page': item['source_page']?.toString(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        imported++;
      }

      await batch.commit(noResult: true);

      final meta = _asMap(response.data?['meta']);
      final lastPage = int.tryParse(
        meta['last_page']?.toString() ?? '',
      );

      if (lastPage == null || page >= lastPage) break;
      page++;
    }

    return imported;
  }

  Future<int> _importCommentaries({
    required String hadithId,
    required String apiHadithId,
  }) async {
    final accumulated = <String, Map<String, dynamic>>{};
    var offset = 0;

    for (var attempt = 0; attempt < 10; attempt++) {
      final response = await _dio.get<Map<String, dynamic>>(
        '/hadiths/$apiHadithId/services/6',
        queryParameters: {
          'per_page': _pageSize,
          // يجب أن يبقى حاصل ضرب per_page في max_chars ضمن حد المصدر.
          'max_chars': _maxCharsPerItem,
          'offset': offset,
        },
      );

      final items = response.data?['data'];
      if (items is! List || items.isEmpty) break;

      var hasMore = false;
      var nextOffset = offset;

      for (final raw in items) {
        if (raw is! Map) continue;

        final item = Map<String, dynamic>.from(raw);
        if (!_isApprovedCommentary(item)) continue;

        final id = item['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final entry = accumulated.putIfAbsent(
          id,
          () => {
            ...item,
            'text': '',
          },
        );

        final chunk = item['text']?.toString() ?? '';
        entry['text'] = '${entry['text']}$chunk';
        entry['truncated'] = item['truncated'] == true;

        if (item['truncated'] == true) {
          hasMore = true;

          final suggested = int.tryParse(
            item['next_offset']?.toString() ?? '',
          );

          if (suggested != null && suggested > nextOffset) {
            nextOffset = suggested;
          }
        }
      }

      if (!hasMore || nextOffset <= offset) break;
      offset = nextOffset;
    }

    final completeItems = accumulated.values.where(
      (item) =>
          item['truncated'] != true &&
          (item['text']?.toString().trim().isNotEmpty ?? false),
    );

    final db = await DatabaseHelper.instance.database;
    var imported = 0;

    await db.transaction((txn) async {
      for (final item in completeItems) {
        final sourceBook = _asMap(item['book']);
        final sourceBookId = sourceBook['id']?.toString() ?? '';
        final sourceTitle = sourceBook['title']?.toString().trim() ?? '';
        final content = item['text']?.toString().trim() ?? '';
        final sourceId = 'hdith_book_$sourceBookId';
        final author = _approvedCommentaries[sourceBookId];

        if (author == null ||
            sourceTitle.isEmpty ||
            content.isEmpty ||
            !_isApprovedCommentary(item)) {
          continue;
        }

        await txn.insert(
          'reference_sources',
          {
            'id': sourceId,
            'title': sourceTitle,
            'author': author == _approvedCommentaries['34']
                ? 'ابن حجر العسقلاني'
                : 'بدر الدين العيني',
            'description': 'شرح موثق مرتبط بحديث من صحيح البخاري',
            'url': sourceBook['url']?.toString(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await txn.insert(
          'hadith_contents',
          {
            'id': 'hdith_${hadithId}_${item['id']}',
            'hadith_id': hadithId,
            'section_id': '1',
            'title': sourceTitle,
            'content': content,
            'source_id': sourceId,
            'author': author == _approvedCommentaries['34']
                ? 'ابن حجر العسقلاني'
                : 'بدر الدين العيني',
            'volume': item['volume']?.toString(),
            'page': item['page']?.toString(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        imported++;
      }
    });

    return imported;
  }

  bool _isApprovedCommentary(Map<String, dynamic> item) {
    final book = _asMap(item['book']);
    final bookId = book['id']?.toString() ?? '';
    final title = _normalizeArabic(book['title']?.toString() ?? '');
    final approvedTitle = _normalizeArabic(
      _approvedCommentaries[bookId] ?? '',
    );

    return approvedTitle.isNotEmpty && title == approvedTitle;
  }

  bool _matchesHadith(String localText, String remoteText) {
    final local = _normalizeArabic(localText);
    final remote = _normalizeArabic(remoteText);

    if (local.length < 20 || remote.isEmpty) return false;

    final probe = local.substring(
      0,
      local.length > 45 ? 45 : local.length,
    );

    return remote.contains(probe);
  }

  String _searchPhrase(String text) {
    final normalized = _normalizeArabic(text);
    if (normalized.length <= 65) return normalized;
    return normalized.substring(0, 65);
  }

  String _normalizeArabic(String text) {
    return text
        .replaceAll(
          RegExp(r'[\u064B-\u065F\u0670\u0640]'),
          '',
        )
        .replaceAll(
          RegExp(r'[^\u0621-\u064A0-9\s]'),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }
}
