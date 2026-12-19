
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/book_repository.dart';
import '../domain/models/book.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

final booksProvider = FutureProvider<List<Book>>((ref) async {
  final repository = ref.watch(bookRepositoryProvider);
  return repository.getAllBooks();
});
