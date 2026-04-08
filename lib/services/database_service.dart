import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';

/// Service for managing local database and Bible data
class DatabaseService {
  static Database? _database;
  BibleData? _bibleData;

  /// Initialize the database
  Future<void> initialize() async {
    await _initDatabase();
    await _loadBibleData();
  }

  /// Get database instance
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Get Bible data
  BibleData? get bibleData => _bibleData;

  /// Initialize SQLite database for user data
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kieli_zhazu.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Bookmarks table
        await db.execute('''
          CREATE TABLE bookmarks (
            id TEXT PRIMARY KEY,
            reference TEXT NOT NULL,
            label TEXT,
            created_at TEXT NOT NULL,
            folder TEXT
          )
        ''');

        // Highlights table
        await db.execute('''
          CREATE TABLE highlights (
            id TEXT PRIMARY KEY,
            reference TEXT NOT NULL,
            color TEXT NOT NULL,
            created_at TEXT NOT NULL,
            UNIQUE(reference)
          )
        ''');

        // Notes table
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            reference TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        // Reading history table
        await db.execute('''
          CREATE TABLE reading_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            reference TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            duration_seconds INTEGER
          )
        ''');

        // Search history table
        await db.execute('''
          CREATE TABLE search_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            query TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            UNIQUE(query)
          )
        ''');

        // Create indexes for faster queries
        await db.execute('CREATE INDEX idx_bookmarks_reference ON bookmarks(reference)');
        await db.execute('CREATE INDEX idx_highlights_reference ON highlights(reference)');
        await db.execute('CREATE INDEX idx_notes_reference ON notes(reference)');
        await db.execute('CREATE INDEX idx_history_timestamp ON reading_history(timestamp)');
      },
    );
  }

  /// Load Bible data from assets
  Future<void> _loadBibleData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/bible.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      _bibleData = BibleData.fromJson(jsonData);
    } catch (e) {
      print('Error loading Bible data: $e');
      // Create empty Bible data as fallback
      _bibleData = BibleData(
        metadata: BibleMetadata(
          title: 'Киелі Жазу',
          subtitle: 'Қазақша аударма',
          version: '1.0',
          language: 'kk',
          booksCount: 66,
          testaments: {},
        ),
        books: [],
      );
    }
  }

  // ============ Bookmarks ============

  /// Save a bookmark
  Future<void> saveBookmark(Bookmark bookmark) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      bookmark.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Delete a bookmark
  Future<void> deleteBookmark(String id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  /// Get all bookmarks
  Future<List<Bookmark>> getBookmarks() async {
    final db = await database;
    final maps = await db.query('bookmarks', orderBy: 'created_at DESC');
    return maps.map((m) => Bookmark.fromJson(m)).toList();
  }

  /// Check if verse is bookmarked
  Future<bool> isBookmarked(VerseReference reference) async {
    final db = await database;
    final result = await db.query(
      'bookmarks',
      where: 'reference = ?',
      whereArgs: [reference.toString()],
    );
    return result.isNotEmpty;
  }

  // ============ Highlights ============

  /// Save a highlight
  Future<void> saveHighlight(Highlight highlight) async {
    final db = await database;
    await db.insert(
      'highlights',
      highlight.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Delete a highlight
  Future<void> deleteHighlight(String id) async {
    final db = await database;
    await db.delete('highlights', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete highlight by reference
  Future<void> deleteHighlightByReference(VerseReference reference) async {
    final db = await database;
    await db.delete('highlights', where: 'reference = ?', whereArgs: [reference.toString()]);
  }

  /// Get all highlights
  Future<List<Highlight>> getHighlights() async {
    final db = await database;
    final maps = await db.query('highlights', orderBy: 'created_at DESC');
    return maps.map((m) => Highlight.fromJson(m)).toList();
  }

  /// Get highlight for a specific verse
  Future<Highlight?> getHighlightForVerse(VerseReference reference) async {
    final db = await database;
    final result = await db.query(
      'highlights',
      where: 'reference = ?',
      whereArgs: [reference.toString()],
    );
    if (result.isEmpty) return null;
    return Highlight.fromJson(result.first);
  }

  /// Get highlights for a chapter
  Future<Map<int, Highlight>> getHighlightsForChapter(String bookId, int chapter) async {
    final db = await database;
    final prefix = '$bookId:$chapter:';
    final result = await db.query(
      'highlights',
      where: 'reference LIKE ?',
      whereArgs: ['$prefix%'],
    );
    
    final map = <int, Highlight>{};
    for (final row in result) {
      final highlight = Highlight.fromJson(row);
      map[highlight.reference.verse] = highlight;
    }
    return map;
  }

  // ============ Notes ============

  /// Save a note
  Future<void> saveNote(Note note) async {
    final db = await database;
    await db.insert(
      'notes',
      note.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Delete a note
  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  /// Get all notes
  Future<List<Note>> getNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'updated_at DESC');
    return maps.map((m) => Note.fromJson(m)).toList();
  }

  /// Get note for a specific verse
  Future<Note?> getNoteForVerse(VerseReference reference) async {
    final db = await database;
    final result = await db.query(
      'notes',
      where: 'reference = ?',
      whereArgs: [reference.toString()],
    );
    if (result.isEmpty) return null;
    return Note.fromJson(result.first);
  }

  /// Get notes for a chapter
  Future<Map<int, Note>> getNotesForChapter(String bookId, int chapter) async {
    final db = await database;
    final prefix = '$bookId:$chapter:';
    final result = await db.query(
      'notes',
      where: 'reference LIKE ?',
      whereArgs: ['$prefix%'],
    );
    
    final map = <int, Note>{};
    for (final row in result) {
      final note = Note.fromJson(row);
      map[note.reference.verse] = note;
    }
    return map;
  }

  // ============ Reading History ============

  /// Add to reading history
  Future<void> addToReadingHistory(ReadingHistoryEntry entry) async {
    final db = await database;
    await db.insert('reading_history', entry.toJson());
  }

  /// Get recent reading history
  Future<List<ReadingHistoryEntry>> getReadingHistory({int limit = 50}) async {
    final db = await database;
    final maps = await db.query(
      'reading_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((m) => ReadingHistoryEntry.fromJson(m)).toList();
  }

  /// Get last read position
  Future<ReadingHistoryEntry?> getLastReadPosition() async {
    final db = await database;
    final result = await db.query(
      'reading_history',
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (result.isEmpty) return null;
    return ReadingHistoryEntry.fromJson(result.first);
  }

  /// Clear reading history
  Future<void> clearReadingHistory() async {
    final db = await database;
    await db.delete('reading_history');
  }

  // ============ Search History ============

  /// Add search query to history
  Future<void> addSearchQuery(String query) async {
    final db = await database;
    await db.insert(
      'search_history',
      {
        'query': query,
        'timestamp': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get recent search queries
  Future<List<String>> getSearchHistory({int limit = 10}) async {
    final db = await database;
    final maps = await db.query(
      'search_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((m) => m['query'] as String).toList();
  }

  /// Clear search history
  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  // ============ Full-Text Search ============

  /// Search verses by text
  Future<List<SearchResult>> searchVerses(String query, {int limit = 100}) async {
    if (_bibleData == null || query.isEmpty) return [];

    final results = <SearchResult>[];
    final queryLower = query.toLowerCase();
    final queryWords = queryLower.split(RegExp(r'\s+'));

    for (final book in _bibleData!.books) {
      for (final chapter in book.chapters) {
        for (final verse in chapter.verses) {
          final textLower = verse.text.toLowerCase();
          
          // Check if all query words are present
          bool matches = queryWords.every((word) => textLower.contains(word));
          
          if (matches) {
            // Find the first match position
            final matchStart = textLower.indexOf(queryWords.first);
            final matchEnd = matchStart + queryWords.first.length;

            results.add(SearchResult(
              reference: VerseReference(
                bookId: book.id,
                chapter: chapter.number,
                verse: verse.number,
              ),
              bookName: book.kazakhName,
              verseText: verse.text,
              matchedText: queryWords.first,
              matchStart: matchStart,
              matchEnd: matchEnd,
            ));

            if (results.length >= limit) {
              return results;
            }
          }
        }
      }
    }

    return results;
  }

  /// Search with Kazakh morphology support
  Future<List<SearchResult>> searchWithMorphology(String query, {int limit = 100}) async {
    // Basic morphology: handle common Kazakh suffixes
    final suffixes = ['дың', 'тің', 'ның', 'нің', 'дан', 'тан', 'нан', 'ден', 
                      'ға', 'ге', 'қа', 'ке', 'да', 'де', 'та', 'те',
                      'ды', 'ді', 'ты', 'ті', 'лар', 'лер', 'дар', 'дер',
                      'мен', 'бен', 'пен'];
    
    String baseQuery = query.toLowerCase();
    
    // Try to find the word stem by removing common suffixes
    for (final suffix in suffixes) {
      if (baseQuery.endsWith(suffix) && baseQuery.length > suffix.length + 2) {
        final stem = baseQuery.substring(0, baseQuery.length - suffix.length);
        final results = await searchVerses(stem, limit: limit);
        if (results.isNotEmpty) return results;
      }
    }
    
    return searchVerses(query, limit: limit);
  }
}
