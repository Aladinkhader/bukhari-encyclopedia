
import 'package:flutter/material.dart';

import '../../../domain/models/search_result.dart';
import 'search_result_tile.dart';
import 'search_empty_state.dart';

class SearchResultsList extends StatelessWidget {
  final List<SearchResult> results;
  final ValueChanged<SearchResult>? onResultTap;

  const SearchResultsList({
    super.key,
    required this.results,
    this.onResultTap,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const SearchEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];

        return SearchResultTile(
          result: result,
          onTap: onResultTap == null
              ? null
              : () => onResultTap!(result),
        );
      },
    );
  }
}
