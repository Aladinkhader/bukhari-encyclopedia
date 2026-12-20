
import 'dart:convert';
import 'package:flutter/services.dart';

import '../validators/chapter_integrity_validator.dart';

class ChapterDatasetService {
  Future<List<Map<String, dynamic>>> loadLocal() async {
    final jsonText = await rootBundle.loadString(
      'assets/data/chapters.json',
    );

    final decoded = jsonDecode(jsonText);

    if (decoded is! List) {
      throw const FormatException('تنسيق الأبواب غير صحيح');
    }

    final chapters = decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final errors = ChapterIntegrityValidator.validate(chapters);

    if (errors.isNotEmpty) {
      throw FormatException(
        'بيانات الأبواب غير سليمة: ${errors.length} أخطاء',
      );
    }

    return chapters;
  }
}
