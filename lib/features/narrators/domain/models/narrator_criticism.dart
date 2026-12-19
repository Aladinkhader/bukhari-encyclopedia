class NarratorCriticism {
  final String id;
  final String narratorId;
  final String scholarName;
  final String statement;
  final String? grade;
  final String sourceId;
  final String? volume;
  final String? page;

  const NarratorCriticism({
    required this.id,
    required this.narratorId,
    required this.scholarName,
    required this.statement,
    this.grade,
    required this.sourceId,
    this.volume,
    this.page,
  });

  factory NarratorCriticism.fromJson(Map<String, dynamic> json) {
    return NarratorCriticism(
      id: json['id'] as String,
      narratorId: json['narrator_id'] as String,
      scholarName: json['scholar_name'] as String,
      statement: json['statement'] as String,
      grade: json['grade'] as String?,
      sourceId: json['source_id'] as String,
      volume: json['volume'] as String?,
      page: json['page'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'narrator_id': narratorId,
      'scholar_name': scholarName,
      'statement': statement,
      'grade': grade,
      'source_id': sourceId,
      'volume': volume,
      'page': page,
    };
  }
}
