import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../providers/sanad_candidate_provider.dart';

class SanadCandidatesReviewPage extends ConsumerWidget {
  const SanadCandidatesReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidates = ref.watch(unreviewedSanadCandidatesProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('مراجعة مرشحي الرواة'),
          centerTitle: true,
        ),
        body: candidates.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text('تعذر تحميل المرشحين: $error'),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد مرشحات قيد المراجعة حالياً.',
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'تنبيه: هذه أسماء مستخرجة آلياً من نصوص الأسانيد، '
                    'وليست أسماء رواة موثقة. يجب مراجعة المصادر '
                    'الحديثية قبل اعتماد أي اسم.',
                    style: TextStyle(
                      height: 1.8,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'عدد المرشحين: ${items.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 12),
                for (final item in items)
                  _CandidateCard(
                    item: item,
                    onReviewed: () async {
                      await ref
                          .read(sanadCandidateRepositoryProvider)
                          .markReviewed(item['id'] as int);

                      ref.invalidate(
                        unreviewedSanadCandidatesProvider,
                      );
                      ref.invalidate(
                        unreviewedSanadCandidatesCountProvider,
                      );
                    },
                    onKeep: () async {
                      await ref
                          .read(sanadCandidateRepositoryProvider)
                          .markNeedsReview(item['id'] as int);

                      ref.invalidate(
                        unreviewedSanadCandidatesProvider,
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onReviewed;
  final VoidCallback onKeep;

  const _CandidateCard({
    required this.item,
    required this.onReviewed,
    required this.onKeep,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['candidate_name']?.toString() ?? '';
    final connector = item['connector_before']?.toString();
    final hadithId = item['hadith_id']?.toString() ?? '';
    final id = item['id'];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('أداة الرواية: ${connector ?? 'غير محددة'}'),
            const SizedBox(height: 4),
            Text('معرّف الحديث: $hadithId'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onKeep,
                    child: const Text('إبقاء للمراجعة'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onReviewed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('اعتماد بعد التحقق'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
