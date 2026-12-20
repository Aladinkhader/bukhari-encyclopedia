
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/book.dart';
import '../../providers/chapter_provider.dart';
import '../../../hadith/providers/hadith_provider.dart';
import '../../../hadith/presentation/pages/chapter_hadiths_page.dart';
import '../../../hadith/presentation/pages/hadith_details_page.dart';

class BookChaptersPage extends ConsumerWidget {
  final Book book;

  const BookChaptersPage({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(chaptersProvider(book.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(book.name),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: chaptersAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text('حدث خطأ: $error'),
          ),
          data: (chapters) {
            if (chapters.isEmpty) {
              return const Center(
                child: Text('لا توجد أبواب مضافة حالياً'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${chapter.order}'),
                    ),
                    title: Text(
                      chapter.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: chapter.description == null
                        ? null
                        : Text(chapter.description!),
                    trailing: const Icon(
                      Icons.arrow_back_ios_new,
                    ),
                    onTap: () async {
                      final hadiths = await ref.read(
                        hadithsByChapterProvider(chapter.id).future,
                      );

                      if (!context.mounted) return;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChapterHadithsPage(
                            chapter: chapter,
                            hadiths: hadiths,
                            onHadithTap: (hadith) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HadithDetailsPage(
                                    hadith: hadith,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
