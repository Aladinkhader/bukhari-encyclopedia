import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/models/reference_source.dart';
import '../../providers/reference_provider.dart';
import '../widgets/reference_details_sheet.dart';

class ReferencesPage extends ConsumerWidget {
  const ReferencesPage({super.key});

  void _showDetails(
    BuildContext context,
    ReferenceSource reference,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (_) => ReferenceDetailsSheet(
        title: reference.title,
        author: reference.author,
        book: reference.publisher ?? reference.description ?? 'غير محدد',
        location: [
          if (reference.edition != null)
            'الطبعة: ${reference.edition}',
          if (reference.publicationYear != null)
            'سنة النشر: ${reference.publicationYear}',
          if (reference.description != null)
            reference.description!,
        ].join('\n').isEmpty
            ? 'لا توجد ملاحظات إضافية.'
            : [
                if (reference.edition != null)
                  'الطبعة: ${reference.edition}',
                if (reference.publicationYear != null)
                  'سنة النشر: ${reference.publicationYear}',
                if (reference.description != null)
                  reference.description!,
              ].join('\n'),
        url: reference.url,
      ),
    );
  }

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
                          'المصادر التي تستند إليها الموسوعة '
                          'في عرض الأحاديث والمعلومات العلمية.',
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
                    _ReferenceCard(
                      reference: reference,
                      onTap: () => _showDetails(
                        context,
                        reference,
                      ),
                    ),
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
  final VoidCallback onTap;

  const _ReferenceCard({
    required this.reference,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),
        leading: const Icon(
          Icons.library_books_outlined,
          color: AppColors.primary,
          size: 27,
        ),
        title: Text(
          reference.title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            reference.author,
            style: const TextStyle(
              color: Color(0xFF45515D),
              fontSize: 12,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 15,
          color: Colors.black45,
        ),
      ),
    );
  }
}
