class Narrator {
  final String id;
  final String name;
  final String? lineage;
  final String? kunyah;
  final String? nickname;
  final String? generation;
  final String? country;
  final String? deathDate;
  final String? biography;

  const Narrator({
    required this.id,
    required this.name,
    this.lineage,
    this.kunyah,
    this.nickname,
    this.generation,
    this.country,
    this.deathDate,
    this.biography,
  });

  factory Narrator.fromJson(Map<String, dynamic> json) {
    return Narrator(
      id: json['id'] as String,
      name: json['name'] as String,
      lineage: json['lineage'] as String?,
      kunyah: json['kunyah'] as String?,
      nickname: json['nickname'] as String?,
      generation: json['generation'] as String?,
      country: json['country'] as String?,
      deathDate: json['death_date'] as String?,
      biography: json['biography'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lineage': lineage,
      'kunyah': kunyah,
      'nickname': nickname,
      'generation': generation,
      'country': country,
      'death_date': deathDate,
      'biography': biography,
    };
  }
}
