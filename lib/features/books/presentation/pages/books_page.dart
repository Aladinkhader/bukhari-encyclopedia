
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/book_provider.dart';
import 'book_chapters_page.dart';

class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('كتب صحيح البخاري'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: booksAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text('حدث خطأ: $error'),
          ),
          data: (books) {
            if (books.isEmpty) {
              return const Center(
                child: Text('لا توجد كتب مضافة حالياً'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${book.order}'),
                    ),
                    title: Text(
                      book.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: book.description == null
                        ? null
                        : Text(book.description!),
                    trailing: const Icon(
                      Icons.arrow_back_ios_new,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookChaptersPage(
                            book: book,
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
