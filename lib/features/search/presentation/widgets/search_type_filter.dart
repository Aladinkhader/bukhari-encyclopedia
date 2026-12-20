
import 'package:flutter/material.dart';

class SearchTypeFilter extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onChanged;

  const SearchTypeFilter({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  static const List<Map<String, String>> filters = [
    {'value': 'all', 'label': 'الكل'},
    {'value': 'hadith', 'label': 'الأحاديث'},
    {'value': 'book', 'label': 'الكتب'},
    {'value': 'chapter', 'label': 'الأبواب'},
    {'value': 'narrator', 'label': 'الرواة'},
  ];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final value = filter['value']!;
          final selected = selectedType == value;

          return ChoiceChip(
            label: Text(filter['label']!),
            selected: selected,
            onSelected: (_) => onChanged(value),
            selectedColor: primary.withValues(alpha: 0.15),
            labelStyle: TextStyle(
              color: selected ? primary : null,
              fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
            ),
          );
        },
      ),
    );
  }
}
