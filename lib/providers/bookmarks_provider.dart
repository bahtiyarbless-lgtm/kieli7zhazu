import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../services/database_service.dart';

/// Provider for managing bookmarks
class BookmarksProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Bookmark> _bookmarks = [];
  bool _isLoading = true;

  List<Bookmark> get bookmarks => _bookmarks;
  bool get isLoading => _isLoading;

  BookmarksProvider() {
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _bookmarks = await _databaseService.getBookmarks();
    } catch (e) {
      _bookmarks = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Add a bookmark
  Future<void> addBookmark(VerseReference reference, {String? label, String? folder}) async {
    final bookmark = Bookmark(
      id: _uuid.v4(),
      reference: reference,
      label: label,
      createdAt: DateTime.now(),
      folder: folder,
    );

    await _databaseService.saveBookmark(bookmark);
    _bookmarks.insert(0, bookmark);
    notifyListeners();
  }

  /// Remove a bookmark
  Future<void> removeBookmark(String id) async {
    await _databaseService.deleteBookmark(id);
    _bookmarks.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  /// Remove bookmark by reference
  Future<void> removeBookmarkByReference(VerseReference reference) async {
    final bookmark = _bookmarks.firstWhere(
      (b) => b.reference == reference,
      orElse: () => Bookmark(
        id: '',
        reference: reference,
        createdAt: DateTime.now(),
      ),
    );

    if (bookmark.id.isNotEmpty) {
      await removeBookmark(bookmark.id);
    }
  }

  /// Check if verse is bookmarked
  bool isBookmarked(VerseReference reference) {
    return _bookmarks.any((b) => b.reference == reference);
  }

  /// Toggle bookmark
  Future<void> toggleBookmark(VerseReference reference) async {
    if (isBookmarked(reference)) {
      await removeBookmarkByReference(reference);
    } else {
      await addBookmark(reference);
    }
  }

  /// Update bookmark label
  Future<void> updateBookmarkLabel(String id, String? label) async {
    final index = _bookmarks.indexWhere((b) => b.id == id);
    if (index != -1) {
      final updated = _bookmarks[index].copyWith(label: label);
      await _databaseService.saveBookmark(updated);
      _bookmarks[index] = updated;
      notifyListeners();
    }
  }

  /// Get bookmarks by folder
  List<Bookmark> getBookmarksByFolder(String? folder) {
    return _bookmarks.where((b) => b.folder == folder).toList();
  }

  /// Get unique folders
  List<String> get folders {
    return _bookmarks
        .where((b) => b.folder != null && b.folder!.isNotEmpty)
        .map((b) => b.folder!)
        .toSet()
        .toList();
  }

  /// Refresh bookmarks
  Future<void> refresh() async {
    await _loadBookmarks();
  }
}
