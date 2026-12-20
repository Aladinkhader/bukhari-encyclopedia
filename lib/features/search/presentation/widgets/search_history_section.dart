
import 'package:flutter/material.dart';

import 'search_history_item.dart';

class SearchHistorySection extends StatelessWidget {
  final List<String> history;
  final ValueChanged<String> onSelect;
  final ValueChanged<String>? onRemove;
  final VoidCallback? onClear;

  const SearchHistorySection({
    super.key,
    required this.history,
    required this.onSelect,
    this.onRemove,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              const Expanded(
                child: Text(
                  'عمليات البحث السابقة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (onClear != null)
                TextButton(
                  onPressed: onClear,
                  child: const Text('مسح الكل'),
                ),
            ],
          ),
        ),
        ...history.map(
          (query) => SearchHistoryItem(
            query: query,
            onTap: () => onSelect(query),
            onRemove: onRemove == null
                ? null
                : () => onRemove!(query),
          ),
        ),
      ],
    );
  }
}
