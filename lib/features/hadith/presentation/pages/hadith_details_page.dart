import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../narrators/providers/narrator_provider.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/hadith_narrator.dart';
import '../widgets/narrator_name_button.dart';
import '../widgets/source_narrator_notice.dart';

class HadithDetailsPage extends StatefulWidget {
  final Hadith hadith;

  const HadithDetailsPage({
    super.key,
    required this.hadith,
  });

  @override
  State<HadithDetailsPage> createState() =>
      _HadithDetailsPageState();
}

class _HadithDetailsPageState
    extends State<HadithDetailsPage> {
  String? selectedSection;

  final List<String> sections = const [
    'شرح الحديث',
    'اللغة',
    'النحو والإعراب',
    'علم الرجال',
    'الشعر',
    'فقه الحديث',
    'فقه التراجم',
  ];

  @override
  Widget build(BuildContext context) {
    final hadith = widget.hadith;

    return Scaffold(
      appBar: AppBar(
        title: Text('الحديث رقم ${hadith.hadithNumber}'),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(18),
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
              Wrap(
                spacing: 5,
                runSpacing: 10,
                children: [
                  for (final narrator in hadith.narrators)
                    NarratorInlineItem(narrator: narrator),
                ],
              ),
              const SizedBox(height: 18),
            ],

            const Divider(),
            const SizedBox(height: 12),

            Text(
              hadith.matn,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 19,
                height: 2,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 26),

            if (selectedSection == null) ...[
              Text(
                'علوم الحديث',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: sections.map((section) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        selectedSection = section;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(
                            alpha: 0.18,
                          ),
                        ),
                      ),
                      child: Text(
                        section,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedSection!,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedSection = null;
                      });
                    },
                    icon: Icon(
                      Icons.keyboard_arrow_up,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const Divider(),
              if (selectedSection == 'علم الرجال')
                SourceNarratorNotice(
                  hadithId: hadith.id,
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: 0.04,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'سيُعرض محتوى هذا القسم هنا.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.8,
                      color: Color(0xFF59636E),
                    ),
                  ),
                ),
            ],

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
              Text('${narrator.connectorBefore} '),
            NarratorNameButton(
              name: narrator.displayName,
              narratorId: narrator.narratorId,
              details: details,
            ),
          ],
        );
      },
    );
  }
}
