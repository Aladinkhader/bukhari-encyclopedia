
import 'package:flutter/services.dart';

import '../mappers/source_dataset_parser.dart';
import '../validators/hadith_integrity_validator.dart';

class HadithDatasetService {
  Future<List<Map<String, dynamic>>> loadLocal() async {
    try {
      final jsonText = await rootBundle.loadString(
        'assets/data/hadiths.json',
      );

      final hadiths = SourceDatasetParser.parse(jsonText);

      final errors = HadithIntegrityValidator.validate(hadiths);

      if (errors.isNotEmpty) {
        throw FormatException(
          'بيانات الأحاديث غير سليمة: ${errors.length} أخطاء',
        );
      }

      return hadiths;
    } on FormatException {
      rethrow;
    } catch (error) {
      throw Exception('تعذر تحميل بيانات الأحاديث: $error');
    }
  }
}
