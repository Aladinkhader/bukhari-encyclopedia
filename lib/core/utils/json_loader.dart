
import 'dart:convert';
import 'package:flutter/services.dart';

class JsonLoader {
  static Future<dynamic> load(String path) async {
    final jsonString = await rootBundle.loadString(path);
    return jsonDecode(jsonString);
  }

  static Future<List<dynamic>> loadList(String path) async {
    final data = await load(path);

    if (data is List) {
      return data;
    }

    throw FormatException('Expected a JSON list in $path');
  }

  static Future<Map<String, dynamic>> loadMap(String path) async {
    final data = await load(path);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw FormatException('Expected a JSON object in $path');
  }
}
