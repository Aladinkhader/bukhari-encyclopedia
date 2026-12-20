
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/encyclopedia_content_loader.dart';
import '../data/repositories/book_repository.dart';
import '../domain/models/book.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

final booksProvider = FutureProvider<List<Book>>((ref) async {
  final repository = ref.watch(bookRepositoryProvider);

  var books = await repository.getAllBooks();

  if (books.isEmpty) {
    final loader = EncyclopediaContentLoader();
    final data = await loader.loadBooks();

    final importedBooks = data.map((item) {
      return Book.fromJson(item);
    }).toList();

    if (importedBooks.isNotEmpty) {
      await repository.insertBooks(importedBooks);
      books = await repository.getAllBooks();
    }
  }

  return books;
});
