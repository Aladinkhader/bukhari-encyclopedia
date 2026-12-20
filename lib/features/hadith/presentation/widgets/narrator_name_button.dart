
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'narrator_info_sheet.dart';

class NarratorNameButton extends StatelessWidget {
  final String name;
  final String narratorId;
  final Map<String, String> details;

  const NarratorNameButton({
    super.key,
    required this.name,
    required this.narratorId,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        NarratorInfoSheet.show(
          context,
          name: name,
          details: {
            ...details,
            '_narratorId': narratorId,
          },
        );
      },
      child: Text(
        name,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
