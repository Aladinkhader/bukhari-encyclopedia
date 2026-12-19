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
      narratorId: json['narrator_id'] as String,
      displayName: json['display_name'] as String,
      connectorBefore: json['connector_before'] as String?,
      order: json['order'] as int,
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
