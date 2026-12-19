
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class HadithSanadDisplay extends StatelessWidget {
  final List<Widget> sanadParts;

  const HadithSanadDisplay({
    super.key,
    required this.sanadParts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        runSpacing: 10,
        children: sanadParts,
      ),
    );
  }
}
