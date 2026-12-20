
import 'package:flutter/material.dart';

class SearchSuggestionTile extends StatelessWidget {
  final String suggestion;
  final VoidCallback onTap;

  const SearchSuggestionTile({
    super.key,
    required this.suggestion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      textDirection: TextDirection.rtl,
      dense: true,
      leading: const Icon(
        Icons.search,
        size: 20,
      ),
      title: Text(
        suggestion,
        textDirection: TextDirection.rtl,
      ),
      trailing: const Icon(
        Icons.north_west,
        size: 16,
      ),
      onTap: onTap,
    );
  }
}
