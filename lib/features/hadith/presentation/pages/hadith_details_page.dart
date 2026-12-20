
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../narrators/providers/narrator_provider.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/hadith_narrator.dart';
import '../widgets/narrator_name_button.dart';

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

            if (hadith.narrators.isNotEmpty) ...[
              Text(
                'سلسلة الإسناد',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                runSpacing: 10,
                children: [
                  for (final narrator in hadith.narrators)
                    NarratorInlineItem(
                      narrator: narrator,
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            const Divider(),
            const SizedBox(height: 12),

            Text(
              hadith.matn,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 19,
                height: 2,
              ),
            ),

            if (hadith.notes != null &&
                hadith.notes!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'ملاحظات',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hadith.notes!,
                style: const TextStyle(height: 1.8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NarratorInlineItem extends ConsumerWidget {
  final HadithNarrator narrator;

  const NarratorInlineItem({
    super.key,
    required this.narrator,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narratorAsync = ref.watch(
      narratorProvider(narrator.narratorId),
    );

    return narratorAsync.when(
      loading: () => Text(
        narrator.displayName,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      error: (_, __) => Text(
        narrator.displayName,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      data: (person) {
        final details = <String, String>{};

        if (person != null) {
          if (person.lineage != null) {
            details['النسب'] = person.lineage!;
          }
          if (person.kunyah != null) {
            details['الكنية'] = person.kunyah!;
          }
          if (person.nickname != null) {
            details['اللقب'] = person.nickname!;
          }
          if (person.generation != null) {
            details['الطبقة'] = person.generation!;
          }
          if (person.country != null) {
            details['البلد'] = person.country!;
          }
          if (person.deathDate != null) {
            details['الوفاة'] = person.deathDate!;
          }
          if (person.biography != null) {
            details['الترجمة'] = person.biography!;
          }
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (narrator.connectorBefore != null)
              Text(
                '${narrator.connectorBefore} ',
                style: const TextStyle(height: 1.8),
              ),
            NarratorNameButton(
              name: narrator.displayName,
              details: details,
            ),
          ],
        );
      },
    );
  }
}
