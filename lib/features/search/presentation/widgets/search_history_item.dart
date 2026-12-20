
import 'package:flutter/material.dart';

class SearchHistoryItem extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const SearchHistoryItem({
    super.key,
    required this.query,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      textDirection: TextDirection.rtl,
      leading: const Icon(Icons.history),
      title: Text(
        query,
        textDirection: TextDirection.rtl,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
      trailing: onRemove == null
          ? null
          : IconButton(
              tooltip: 'حذف',
              icon: const Icon(Icons.close, size: 20),
              onPressed: onRemove,
            ),
    );
  }
}
