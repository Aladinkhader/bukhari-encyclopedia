
import 'package:flutter/material.dart';

import 'search_suggestion_tile.dart';

class SearchSuggestionsList extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSelect;

  const SearchSuggestionsList({
    super.key,
    required this.suggestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: suggestions.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];

        return SearchSuggestionTile(
          suggestion: suggestion,
          onTap: () => onSelect(suggestion),
        );
      },
    );
  }
}
