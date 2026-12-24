class SourceSanadParser {
  static const List<String> _connectors = [
    'حدثنا',
    'حدثني',
    'أخبرنا',
    'أخبرني',
    'أنبأنا',
    'أنبأني',
    'سمعت',
    'عن',
  ];

  static List<Map<String, dynamic>> parse(String sanad) {
    final text = sanad
        .replaceAll('رضى الله عنه', '')
        .replaceAll('رضي الله عنه', '')
        .replaceAll('رضى الله عنها', '')
        .replaceAll('رضي الله عنها', '')
        .replaceAll('صلى الله عليه وسلم', '')
        .replaceAll('عليه السلام', '')
        .trim();

    if (text.isEmpty) return [];

    final escaped = _connectors
        .map(RegExp.escape)
        .join('|');

    final pattern = RegExp(
      '(?:^|[،,:؛\\s]+)($escaped)\\s+',
    );

    final matches = pattern.allMatches(text).toList();
    final results = <Map<String, dynamic>>[];

    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      final start = match.end;
      final end = i + 1 < matches.length
          ? matches[i + 1].start
          : text.length;

      if (start >= end) continue;

      final name = text
          .substring(start, end)
          .replaceAll(RegExp(r'[،,:؛]+$'), '')
          .trim();

      if (name.isEmpty) continue;

      results.add({
        'order': results.length + 1,
        'connector': match.group(1),
        'raw_name': name,
        'verified': 0,
        'needs_review': 1,
      });
    }

    return results;
  }
}
