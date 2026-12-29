import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/chapter.dart';
import '../../providers/chapter_heading_provider.dart';
import '../../../hadith/domain/models/hadith.dart';
import '../../../hadith/providers/hadith_provider.dart';
import '../../../hadith/presentation/pages/chapter_hadiths_page.dart';
import '../../../hadith/presentation/pages/hadith_details_page.dart';

class ChapterHeadingsPage extends ConsumerWidget {
  final Chapter chapter;

  const ChapterHeadingsPage({
    super.key,
    required this.chapter,
  });

  static const Color primaryColor = Color(0xFF073B87);
  static const Color cyanColor = Color(0xFF08BCEB);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final headingsAsync =
        ref.watch(chapterHeadingsProvider(chapter.id));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F6FA),
        appBar: AppBar(
          title: Text(chapter.name),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        body: headingsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text('تعذر تحميل الأبواب: $error'),
          ),
          data: (headings) {
            if (headings.isEmpty) {
              return const Center(
                child: Text('لا توجد تراجم أبواب متاحة حالياً'),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'أبواب الكتاب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${headings.length} باب',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...headings.map((heading) {
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            cyanColor.withValues(alpha: 0.13),
                        foregroundColor: primaryColor,
                        child: Text('${heading.headingNumber}'),
                      ),
                      title: Text(
                        heading.title,
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          height: 1.6,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_back_ios_new,
                        color: cyanColor,
                        size: 17,
                      ),
                      onTap: () async {
                        try {
                          final ids = await ref.read(
                            headingHadithIdsProvider(
                              heading.id,
                            ).future,
                          );

                          final allHadiths = await ref.read(
                            hadithsByChapterProvider(
                              chapter.id,
                            ).future,
                          );

                          final hadithMap = {
                            for (final hadith in allHadiths)
                              hadith.id: hadith,
                          };

                          final hadiths = ids
                              .map((id) => hadithMap[id])
                              .whereType<Hadith>()
                              .toList();

                          if (!context.mounted) return;

                          if (hadiths.isEmpty) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'لم يتم ربط أحاديث بهذا الباب بعد.',
                                ),
                              ),
                            );
                            return;
                          }

                          final headingChapter = Chapter(
                            id: heading.id,
                            bookId: chapter.bookId,
                            name: heading.title,
                            order: heading.headingNumber,
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChapterHadithsPage(
                                chapter: headingChapter,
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
                                'تعذر تحميل أحاديث الباب: $error',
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
