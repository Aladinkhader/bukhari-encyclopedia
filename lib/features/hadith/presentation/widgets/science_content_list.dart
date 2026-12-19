
import 'package:flutter/material.dart';

import 'empty_section_message.dart';
import 'science_content_card.dart';

class ScienceContentList extends StatelessWidget {
  final List<Map<String, String>> items;

  const ScienceContentList({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptySectionMessage();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return ScienceContentCard(
          title: item['title'] ?? '',
          content: item['content'] ?? '',
        );
      },
    );
  }
}
