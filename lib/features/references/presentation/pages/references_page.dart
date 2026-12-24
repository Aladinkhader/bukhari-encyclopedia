import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/models/reference_source.dart';
import '../../providers/reference_provider.dart';

class ReferencesPage extends ConsumerWidget {
  const ReferencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final references = ref.watch(referencesProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('المصادر والمراجع'),
          centerTitle: true,
        ),
        body: references.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 42,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 10),
                const Text('تعذر تحميل المصادر والمراجع'),
                TextButton(
                  onPressed: () {
                    ref.invalidate(referencesProvider);
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Center(
                child: Text('لا توجد مصادر مسجلة حالياً.'),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(referencesProvider);
                await ref.read(referencesProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF073B87),
                          Color(0xFF087DB5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'المراجع العلمية',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'المصادر التي تستند إليها الموسوعة في عرض '
                          'الأحاديث والمعلومات العلمية.',
                          style: TextStyle(
                            color: Colors.white,
                            height: 1.7,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'عدد المصادر: ${items.length}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final reference in items)
                    _ReferenceCard(reference: reference),
                  const SizedBox(height: 20),
                  const Text(
                    'تُراجع بيانات المراجع وتفاصيل الطبعات '
                    'قبل اعتماد أي نقل علمي.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                      height: 1.8,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  final ReferenceSource reference;

  const _ReferenceCard({
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.library_books_outlined,
                  color: AppColors.primary,
                  size: 25,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reference.title,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _detail('المؤلف أو الجهة', reference.author),
            if (reference.publisher != null)
              _detail('الناشر', reference.publisher!),
            if (reference.publicationYear != null)
              _detail('سنة النشر', reference.publicationYear!),
            if (reference.edition != null)
              _detail('الطبعة', reference.edition!),
            if (reference.description != null)
              _detail('ملاحظات', reference.description!),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Color(0xFF45515D),
            fontSize: 13,
            height: 1.6,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
