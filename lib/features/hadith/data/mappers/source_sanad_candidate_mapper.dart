import 'source_sanad_parser.dart';

class SourceSanadCandidateMapper {
  static List<Map<String, dynamic>> map(
    Map<String, dynamic> source,
  ) {
    final arabic = source['arabic']?.toString() ?? '';
    final separator = arabic.indexOf('\n');

    if (separator <= 0) return [];

    final sanad = arabic.substring(0, separator).trim();

    return SourceSanadParser.parse(sanad).map((item) {
      return {
        'hadith_id': source['id'].toString(),
        'candidate_name': item['raw_name'],
        'connector_before': item['connector'],
        'candidate_order': item['order'],
        'verified': 0,
        'needs_review': 1,
      };
    }).toList();
  }

  static List<Map<String, dynamic>> mapList(
    List<dynamic> hadiths,
  ) {
    return hadiths
        .whereType<Map>()
        .expand(
          (item) => map(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}
