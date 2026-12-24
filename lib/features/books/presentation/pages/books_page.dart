import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/chapter_provider.dart';
import '../../../hadith/providers/hadith_provider.dart';
import '../../../hadith/presentation/pages/chapter_hadiths_page.dart';
import '../../../hadith/presentation/pages/hadith_details_page.dart';

class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  static const Color primaryColor = Color(0xFF073B87);
  static const Color cyanColor = Color(0xFF08BCEB);
  static const Color backgroundColor = Color(0xFFF3F6FA);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(chaptersProvider('1'));

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('كتب صحيح البخاري'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: booksAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'تعذر تحميل الكتب:\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (books) {
            if (books.isEmpty) {
              return const Center(
                child: Text('لا توجد كتب مضافة حالياً'),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        primaryColor,
                        Color(0xFF087DB5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الجامع الصحيح',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${books.length} كتاباً',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'اختر الكتاب لعرض أحاديثه.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ...books.map((book) {
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            primaryColor.withValues(alpha: 0.09),
                        foregroundColor: primaryColor,
                        child: Text('${book.order}'),
                      ),
                      title: Text(
                        book.name.replaceFirst('كتاب ', ''),
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: const Text('عرض أحاديث الكتاب'),
                      trailing: const Icon(
                        Icons.arrow_back_ios_new,
                        color: cyanColor,
                        size: 18,
                      ),
                      onTap: () async {
                        try {
                          final hadiths = await ref.read(
                            hadithsByChapterProvider(book.id).future,
                          );

                          if (!context.mounted) return;

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChapterHadithsPage(
                                chapter: book,
                                hadiths: hadiths,
                                onHadithTap: (hadith) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          HadithDetailsPage(
                                        hadith: hadith,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        } catch (error) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                'تعذر تحميل الأحاديث: $error',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
