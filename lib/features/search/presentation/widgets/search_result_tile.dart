
import 'package:flutter/material.dart';

import '../../../domain/models/search_result.dart';
import '../../../../core/constants/app_colors.dart';

class SearchResultTile extends StatelessWidget {
  final SearchResult result;
  final VoidCallback? onTap;

  const SearchResultTile({
    super.key,
    required this.result,
    this.onTap,
  });

  IconData get _icon {
    switch (result.type) {
      case 'book':
        return Icons.menu_book;
      case 'chapter':
        return Icons.list_alt;
      case 'narrator':
        return Icons.person;
      default:
        return Icons.article;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          _icon,
          color: AppColors.primary,
        ),
        title: Text(
          result.title,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          result.snippet,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.rtl,
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
