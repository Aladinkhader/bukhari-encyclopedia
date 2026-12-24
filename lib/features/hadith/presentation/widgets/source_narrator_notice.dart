import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../providers/narrator_source_provider.dart';

class SourceNarratorNotice extends ConsumerWidget {
  final String hadithId;

  const SourceNarratorNotice({
    super.key,
    required this.hadithId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceAsync =
        ref.watch(narratorSourceRecordProvider(hadithId));

    return sourceAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (record) {
        if (record == null) return const SizedBox.shrink();

        final sourceText =
            record['source_text']?.toString() ?? '';
        final englishNarrator =
            record['english_narrator']?.toString() ?? '';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'بيانات الإسناد من المصدر',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'هذه بيانات مصدرية أولية، وليست سلسلة رواة محققة.',
                style: TextStyle(
                  color: Color(0xFF9A6B20),
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
              if (englishNarrator.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'اسم الراوي في المصدر:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    englishNarrator,
                    textAlign: TextAlign.left,
                    style: const TextStyle(height: 1.7),
                  ),
                ),
              ],
              if (sourceText.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'النص العربي الأصلي:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  sourceText,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(height: 1.9),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
