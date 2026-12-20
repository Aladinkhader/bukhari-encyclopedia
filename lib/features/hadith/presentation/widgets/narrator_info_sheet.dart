
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../narrators/providers/narrator_criticism_provider.dart';

class NarratorInfoSheet extends ConsumerWidget {
  final String name;
  final Map<String, String> details;

  const NarratorInfoSheet({
    super.key,
    required this.name,
    required this.details,
  });

  static void show(
    BuildContext context, {
    required String name,
    required Map<String, String> details,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => NarratorInfoSheet(
        name: name,
        details: details,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narratorId = ref.watch(
      narratorSearchProvider(name),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              ...details.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        entry.value,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(height: 1.8),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 30),
              Text(
                'الجرح والتعديل',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              narratorId.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (_, __) => const Text(
                  'تعذر تحميل أقوال العلماء',
                ),
                data: (narrators) {
                  final person = narrators.where(
                    (item) => item.name == name,
                  );

                  if (person.isEmpty) {
                    return const Text(
                      'لا توجد ترجمة مرتبطة بهذا الاسم حالياً',
                    );
                  }

                  final criticisms = ref.watch(
                    narratorCriticismsProvider(
                      person.first.id,
                    ),
                  );

                  return criticisms.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (_, __) => const Text(
                      'تعذر تحميل أقوال العلماء',
                    ),
                    data: (items) {
                      if (items.isEmpty) {
                        return const Text(
                          'لم تُضف أقوال الجرح والتعديل لهذا الراوي بعد.',
                        );
                      }

                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 16,
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.scholarName,
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.statement,
                                  style: const TextStyle(
                                    height: 1.8,
                                  ),
                                ),
                                if (item.grade != null)
                                  Text('الحكم: ${item.grade}'),
                                if (item.volume != null ||
                                    item.page != null)
                                  Text(
                                    'الموضع: '
                                    '${item.volume ?? ''} '
                                    '${item.page ?? ''}',
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
