
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/models/hadith.dart';

class HadithDetailsPage extends StatelessWidget {
  final Hadith hadith;

  const HadithDetailsPage({
    super.key,
    required this.hadith,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الحديث رقم ${hadith.hadithNumber}'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'نص الحديث',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (hadith.sanadIntro.isNotEmpty) ...[
              Text(
                hadith.sanadIntro,
                style: const TextStyle(
                  fontSize: 17,
                  height: 2,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              hadith.matn,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 19,
                height: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
