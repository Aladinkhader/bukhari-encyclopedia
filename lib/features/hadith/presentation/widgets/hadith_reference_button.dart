
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class HadithReferenceButton extends StatelessWidget {
  final VoidCallback onPressed;

  const HadithReferenceButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.menu_book_outlined),
      label: const Text('مرجع المعلومة'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(
          color: AppColors.primary,
        ),
      ),
    );
  }
}
