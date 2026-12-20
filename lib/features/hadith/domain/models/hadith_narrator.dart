
class HadithNarrator {
  final String narratorId;
  final String displayName;
  final String? connectorBefore;
  final int order;

  const HadithNarrator({
    required this.narratorId,
    required this.displayName,
    this.connectorBefore,
    required this.order,
  });

  factory HadithNarrator.fromJson(Map<String, dynamic> json) {
    return HadithNarrator(
      narratorId: json['narrator_id'].toString(),
      displayName: json['display_name']?.toString() ?? '',
      connectorBefore: json['connector_before']?.toString(),
      order: int.tryParse(json['order'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'narrator_id': narratorId,
      'display_name': displayName,
      'connector_before': connectorBefore,
      'order': order,
    };
  }
}
