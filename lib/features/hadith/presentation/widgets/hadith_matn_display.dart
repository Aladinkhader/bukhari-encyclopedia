
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class HadithMatnDisplay extends StatelessWidget {
  final String matn;

  const HadithMatnDisplay({
    super.key,
    required this.matn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.12),
        ),
      ),
      child: Text(
        matn,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
        style: const TextStyle(
          fontSize: 19,
          height: 2,
          color: Color(0xFF222222),
        ),
      ),
    );
  }
}
