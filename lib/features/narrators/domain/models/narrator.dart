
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
    String? readString(String key) {
      final value = json[key];
      return value == null ? null : value.toString();
    }

    return Narrator(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      lineage: readString('lineage'),
      kunyah: readString('kunyah'),
      nickname: readString('nickname'),
      generation: readString('generation'),
      country: readString('country'),
      deathDate: readString('death_date'),
      biography: readString('biography'),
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
