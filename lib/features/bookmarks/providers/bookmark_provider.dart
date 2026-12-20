
import 'package:flutter/foundation.dart';

import '../data/bookmark_repository.dart';
import '../domain/models/bookmark.dart';

class BookmarkProvider extends ChangeNotifier {
  final BookmarkRepository _repository;

  BookmarkProvider({
    BookmarkRepository? repository,
  }) : _repository = repository ?? BookmarkRepository();

  List<Bookmark> _bookmarks = [];
  bool _isLoading = false;
  String? _error;

  List<Bookmark> get bookmarks => List.unmodifiable(_bookmarks);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBookmarks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookmarks = await _repository.getAll();
    } catch (_) {
      _error = 'تعذر تحميل المحفوظات';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isBookmarked(String hadithId) {
    return _bookmarks.any(
      (bookmark) => bookmark.hadithId == hadithId,
    );
  }

  Future<void> toggleBookmark({
    required String hadithId,
    String? note,
  }) async {
    if (isBookmarked(hadithId)) {
      await removeBookmark(hadithId);
    } else {
      await addBookmark(
        hadithId: hadithId,
        note: note,
      );
    }
  }

  Future<void> addBookmark({
    required String hadithId,
    String? note,
  }) async {
    try {
      await _repository.add(
        hadithId: hadithId,
        note: note,
      );

      await loadBookmarks();
    } catch (_) {
      _error = 'تعذر حفظ الحديث';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeBookmark(String hadithId) async {
    await _repository.remove(hadithId);

    _bookmarks = _bookmarks
        .where((item) => item.hadithId != hadithId)
        .toList();

    notifyListeners();
  }

  Future<void> updateNote({
    required String hadithId,
    String? note,
  }) async {
    await _repository.updateNote(
      hadithId: hadithId,
      note: note,
    );

    await loadBookmarks();
  }

  Future<void> clearBookmarks() async {
    await _repository.clearAll();
    _bookmarks = [];
    notifyListeners();
  }
}
