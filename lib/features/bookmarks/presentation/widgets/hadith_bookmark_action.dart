
import 'package:flutter/material.dart';

import '../../../providers/bookmark_provider.dart';

class HadithBookmarkAction extends StatelessWidget {
  final String hadithId;
  final BookmarkProvider provider;

  const HadithBookmarkAction({
    super.key,
    required this.hadithId,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, child) {
        final saved = provider.isBookmarked(hadithId);

        return IconButton(
          tooltip: saved ? 'إزالة من المحفوظات' : 'حفظ الحديث',
          onPressed: () async {
            try {
              await provider.toggleBookmark(
                hadithId: hadithId,
              );
            } catch (_) {
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تعذر حفظ الحديث'),
                ),
              );
            }
          },
          icon: Icon(
            saved ? Icons.bookmark : Icons.bookmark_border,
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      },
    );
  }
}
