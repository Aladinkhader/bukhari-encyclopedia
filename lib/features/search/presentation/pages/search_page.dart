
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../hadith/providers/hadith_provider.dart';
import '../../../hadith/presentation/pages/hadith_details_page.dart';
import '../../providers/search_provider.dart';
import '../widgets/search_field.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String query = '';

  String _typeName(String type) {
    switch (type) {
      case 'book':
        return 'كتاب';
      case 'chapter':
        return 'باب';
      case 'hadith':
        return 'حديث';
      case 'narrator':
        return 'راوٍ';
      default:
        return 'نتيجة';
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'book':
        return Icons.menu_book;
      case 'chapter':
        return Icons.library_books;
      case 'hadith':
        return Icons.article_outlined;
      case 'narrator':
        return Icons.person_outline;
      default:
        return Icons.search;
    }
  }

  Future<void> _openResult(
    Map<String, Object?> item,
  ) async {
    final type = item['type']?.toString() ?? '';
    final id = item['id']?.toString() ?? '';

    if (type != 'hadith' || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يمكن فتح نتائج الأحاديث حالياً.'),
        ),
      );
      return;
    }

    try {
      final hadith = await ref.read(
        hadithDetailsProvider(id).future,
      );

      if (!mounted) return;

      if (hadith == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لم يتم العثور على الحديث.'),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HadithDetailsPage(hadith: hadith),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح الحديث.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = query.length < 2
        ? null
        : ref.watch(searchProvider(query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('البحث في الموسوعة'),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SearchField(
                onChanged: (value) {
                  setState(() {
                    query = value.trim();
                  });
                },
                hintText: 'ابحث عن حديث أو كتاب أو راوٍ...',
              ),
            ),
            Expanded(
              child: query.isEmpty
                  ? const Center(
                      child: Text('ابدأ بكتابة كلمة للبحث'),
                    )
                  : query.length < 2
                      ? const Center(
                          child: Text('اكتب حرفين على الأقل'),
                        )
                      : results!.when(
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (_, __) => const Center(
                            child: Text('تعذر تنفيذ البحث'),
                          ),
                          data: (items) {
                            if (items.isEmpty) {
                              return const Center(
                                child: Text('لا توجد نتائج مطابقة'),
                              );
                            }

                            return ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final type =
                                    item['type']?.toString() ?? '';

                                return Card(
                                  color: Colors.white,
                                  child: ListTile(
                                    onTap: () => _openResult(item),
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          AppColors.lightBlue,
                                      child: Icon(
                                        _typeIcon(type),
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    title: Text(
                                      item['title']?.toString() ?? '',
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        height: 1.6,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding:
                                          const EdgeInsets.only(top: 6),
                                      child: Text(
                                        _typeName(type),
                                        style: TextStyle(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_back_ios_new,
                                      size: 16,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
