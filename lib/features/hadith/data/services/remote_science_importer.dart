
import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../domain/models/hadith.dart';

class RemoteScienceImporter {
  static const String _baseUrl = 'https://hdith.com/api/v1';
  static const int _maxChars = 20000;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 45),
      headers: {'Accept': 'application/json'},
    ),
  );

  Future<int> importForHadith(Hadith hadith) async {
    final phrase = _searchPhrase(hadith.matn);
    if (phrase.length < 20) return 0;

    final searchResponse = await _dio.get<Map<String, dynamic>>(
      '/hadiths/search',
      queryParameters: {
        'q': phrase,
        'book_id': 1,
        'mode': 'partial',
        'per_page': 50,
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

      final detailResponse =
          await _dio.get<Map<String, dynamic>>(
        '/hadiths/$apiId',
        queryParameters: {'max_chars': _maxChars},
      );

      final detail = _asMap(detailResponse.data?['data']);
      final remoteText = detail['text']?.toString() ?? '';

      if (detail['truncated'] == true ||
          !_matchesHadith(hadith.matn, remoteText)) {
        continue;
      }

      return _importCommentaries(
        hadithId: hadith.id,
        apiHadithId: apiId,
      );
    }

    return 0;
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
          'per_page': 50,
          'max_chars': _maxChars,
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

        final sourceBookId =
            sourceBook['id']?.toString() ?? '';
        final sourceTitle =
            sourceBook['title']?.toString().trim() ?? '';
        final content =
            item['text']?.toString().trim() ?? '';

        if (sourceBookId.isEmpty ||
            sourceTitle.isEmpty ||
            content.isEmpty) {
          continue;
        }

        final sourceId = 'hdith_book_$sourceBookId';

        await txn.insert(
          'reference_sources',
          {
            'id': sourceId,
            'title': sourceTitle,
            'author': 'مصدر رقمي عبر واجهة حديث',
            'description': 'نص شرح مرتبط بالحديث',
            'url': sourceBook['url']?.toString(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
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
            'author': null,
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
