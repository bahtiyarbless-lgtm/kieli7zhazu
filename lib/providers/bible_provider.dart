import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../services/database_service.dart';

/// Provider for Bible data and navigation
class BibleProvider extends ChangeNotifier {
  final DatabaseService _databaseService;

  // Current navigation state
  String _currentBookId = 'gen';
  int _currentChapter = 1;
  int _currentVerse = 1;
  bool _isLoading = true;

  // Search state
  String _searchQuery = '';
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;

  BibleProvider(this._databaseService) {
    _initialize();
  }

  Future<void> _initialize() async {
    _isLoading = false;
    notifyListeners();
  }

  // Getters
  bool get isLoading => _isLoading;
  String get currentBookId => _currentBookId;
  int get currentChapter => _currentChapter;
  int get currentVerse => _currentVerse;
  String get searchQuery => _searchQuery;
  List<SearchResult> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  /// Get Bible data
  BibleData? get bibleData => _databaseService.bibleData;

  /// Get metadata
  BibleMetadata? get metadata => _databaseService.bibleData?.metadata;

  /// Get all books
  List<Book> get books => _databaseService.bibleData?.books ?? [];

  /// Get Old Testament books (Таурат)
  List<Book> get oldTestamentBooks =>
      books.where((b) => b.testament == 'taurat').toList();

  /// Get New Testament books (Інжіл)
  List<Book> get newTestamentBooks =>
      books.where((b) => b.testament == 'injil').toList();

  /// Get current book
  Book? get currentBook => _databaseService.bibleData?.getBookById(_currentBookId);

  /// Get current chapter data
  Chapter? get currentChapterData {
    final book = currentBook;
    if (book == null) return null;
    try {
      return book.chapters.firstWhere((c) => c.number == _currentChapter);
    } catch (_) {
      return book.chapters.isNotEmpty ? book.chapters.first : null;
    }
  }

  /// Get current verse reference
  VerseReference get currentReference => VerseReference(
    bookId: _currentBookId,
    chapter: _currentChapter,
    verse: _currentVerse,
  );

  /// Get formatted current location
  String get currentLocationFormatted {
    final book = currentBook;
    if (book == null) return '';
    return '${book.kazakhName} $_currentChapter:$_currentVerse';
  }

  /// Navigate to a specific book
  void goToBook(String bookId) {
    final book = _databaseService.bibleData?.getBookById(bookId);
    if (book == null) return;

    _currentBookId = bookId;
    _currentChapter = 1;
    _currentVerse = 1;
    notifyListeners();
    _saveReadingPosition();
  }

  /// Navigate to a specific chapter
  void goToChapter(int chapter) {
    final book = currentBook;
    if (book == null) return;

    if (chapter >= 1 && chapter <= book.chapterCount) {
      _currentChapter = chapter;
      _currentVerse = 1;
      notifyListeners();
      _saveReadingPosition();
    }
  }

  /// Navigate to a specific verse
  void goToVerse(int verse) {
    final chapterData = currentChapterData;
    if (chapterData == null) return;

    if (verse >= 1 && verse <= chapterData.verseCount) {
      _currentVerse = verse;
      notifyListeners();
      _saveReadingPosition();
    }
  }

  /// Navigate to a specific reference
  void goToReference(VerseReference reference) {
    _currentBookId = reference.bookId;
    _currentChapter = reference.chapter;
    _currentVerse = reference.verse;
    notifyListeners();
    _saveReadingPosition();
  }

  /// Go to next chapter
  void nextChapter() {
    final book = currentBook;
    if (book == null) return;

    if (_currentChapter < book.chapterCount) {
      _currentChapter++;
      _currentVerse = 1;
      notifyListeners();
      _saveReadingPosition();
    } else {
      // Go to next book
      final currentIndex = books.indexWhere((b) => b.id == _currentBookId);
      if (currentIndex < books.length - 1) {
        _currentBookId = books[currentIndex + 1].id;
        _currentChapter = 1;
        _currentVerse = 1;
        notifyListeners();
        _saveReadingPosition();
      }
    }
  }

  /// Go to previous chapter
  void previousChapter() {
    if (_currentChapter > 1) {
      _currentChapter--;
      _currentVerse = 1;
      notifyListeners();
      _saveReadingPosition();
    } else {
      // Go to previous book
      final currentIndex = books.indexWhere((b) => b.id == _currentBookId);
      if (currentIndex > 0) {
        final prevBook = books[currentIndex - 1];
        _currentBookId = prevBook.id;
        _currentChapter = prevBook.chapterCount;
        _currentVerse = 1;
        notifyListeners();
        _saveReadingPosition();
      }
    }
  }

  /// Check if can go to next chapter
  bool get canGoNext {
    final currentIndex = books.indexWhere((b) => b.id == _currentBookId);
    final book = currentBook;
    if (book == null) return false;

    return _currentChapter < book.chapterCount || currentIndex < books.length - 1;
  }

  /// Check if can go to previous chapter
  bool get canGoPrevious {
    final currentIndex = books.indexWhere((b) => b.id == _currentBookId);
    return _currentChapter > 1 || currentIndex > 0;
  }

  /// Save reading position to history
  Future<void> _saveReadingPosition() async {
    await _databaseService.addToReadingHistory(ReadingHistoryEntry(
      reference: currentReference,
      timestamp: DateTime.now(),
    ));
  }

  /// Search verses
  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchQuery = '';
      _searchResults = [];
      notifyListeners();
      return;
    }

    _searchQuery = query;
    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _databaseService.searchWithMorphology(query);
      await _databaseService.addSearchQuery(query);
    } catch (e) {
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }

  /// Get search history
  Future<List<String>> getSearchHistory() async {
    return _databaseService.getSearchHistory();
  }

  /// Clear search history
  Future<void> clearSearchHistory() async {
    await _databaseService.clearSearchHistory();
    notifyListeners();
  }

  /// Get reading history
  Future<List<ReadingHistoryEntry>> getReadingHistory({int limit = 50}) async {
    return _databaseService.getReadingHistory(limit: limit);
  }

  /// Get last read position
  Future<ReadingHistoryEntry?> getLastReadPosition() async {
    return _databaseService.getLastReadPosition();
  }

  /// Restore last reading position
  Future<void> restoreLastPosition() async {
    final last = await getLastReadPosition();
    if (last != null) {
      goToReference(last.reference);
    }
  }

  /// Get verse by reference
  Verse? getVerse(VerseReference reference) {
    return _databaseService.bibleData?.getVerse(reference);
  }

  /// Get book by ID
  Book? getBookById(String id) {
    return _databaseService.bibleData?.getBookById(id);
  }

  /// Get chapter verse count
  int getChapterVerseCount(String bookId, int chapter) {
    final book = getBookById(bookId);
    if (book == null) return 0;

    try {
      final chapterData = book.chapters.firstWhere((c) => c.number == chapter);
      return chapterData.verseCount;
    } catch (_) {
      return 0;
    }
  }

  /// Get highlights for current chapter
  Future<Map<int, dynamic>> getHighlightsForCurrentChapter() async {
    return _databaseService.getHighlightsForChapter(_currentBookId, _currentChapter);
  }

  /// Get notes for current chapter
  Future<Map<int, dynamic>> getNotesForCurrentChapter() async {
    return _databaseService.getNotesForChapter(_currentBookId, _currentChapter);
  }
}
