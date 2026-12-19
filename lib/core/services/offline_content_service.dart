
import 'dart:convert';

import 'package:flutter/services.dart';

class OfflineContentService {
  Future<List<Map<String, dynamic>>> loadJsonList(
    String assetPath,
  ) async {
    try {
      final jsonString = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(jsonString);

      if (decoded is! List) {
        throw const FormatException(
          'ملف المحتوى يجب أن يحتوي على قائمة',
        );
      }

      return decoded
          .map(
            (item) => Map<String, dynamic>.from(item as Map),
          )
          .toList();
    } catch (error) {
      throw Exception(
        'تعذر تحميل المحتوى المحلي: $error',
      );
    }
  }

  Future<Map<String, dynamic>> loadJsonObject(
    String assetPath,
  ) async {
    final jsonString = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(jsonString);

    if (decoded is! Map) {
      throw const FormatException(
        'ملف المحتوى يجب أن يحتوي على كائن',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }
}
