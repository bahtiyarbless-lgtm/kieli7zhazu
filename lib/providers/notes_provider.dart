import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../services/database_service.dart';

/// Provider for managing personal notes and highlights
class NotesProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Note> _notes = [];
  List<Highlight> _highlights = [];
  bool _isLoading = true;

  List<Note> get notes => _notes;
  List<Highlight> get highlights => _highlights;
  bool get isLoading => _isLoading;

  NotesProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = await _databaseService.getNotes();
      _highlights = await _databaseService.getHighlights();
    } catch (e) {
      _notes = [];
      _highlights = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // ============ Notes ============

  /// Add or update a note
  Future<void> saveNote(VerseReference reference, String content) async {
    final existing = _notes.firstWhere(
      (n) => n.reference == reference,
      orElse: () => Note(
        id: '',
        reference: reference,
        content: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    final note = Note(
      id: existing.id.isNotEmpty ? existing.id : _uuid.v4(),
      reference: reference,
      content: content,
      createdAt: existing.id.isNotEmpty ? existing.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _databaseService.saveNote(note);

    if (existing.id.isNotEmpty) {
      final index = _notes.indexWhere((n) => n.id == existing.id);
      _notes[index] = note;
    } else {
      _notes.insert(0, note);
    }

    notifyListeners();
  }

  /// Delete a note
  Future<void> deleteNote(String id) async {
    await _databaseService.deleteNote(id);
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Get note for a verse
  Note? getNoteForVerse(VerseReference reference) {
    try {
      return _notes.firstWhere((n) => n.reference == reference);
    } catch (_) {
      return null;
    }
  }

  /// Check if verse has a note
  bool hasNote(VerseReference reference) {
    return _notes.any((n) => n.reference == reference);
  }

  // ============ Highlights ============

  /// Add or update a highlight
  Future<void> setHighlight(VerseReference reference, HighlightColor color) async {
    // Remove existing highlight if any
    await removeHighlight(reference);

    final highlight = Highlight(
      id: _uuid.v4(),
      reference: reference,
      color: color,
      createdAt: DateTime.now(),
    );

    await _databaseService.saveHighlight(highlight);
    _highlights.insert(0, highlight);
    notifyListeners();
  }

  /// Remove a highlight
  Future<void> removeHighlight(VerseReference reference) async {
    await _databaseService.deleteHighlightByReference(reference);
    _highlights.removeWhere((h) => h.reference == reference);
    notifyListeners();
  }

  /// Get highlight for a verse
  Highlight? getHighlightForVerse(VerseReference reference) {
    try {
      return _highlights.firstWhere((h) => h.reference == reference);
    } catch (_) {
      return null;
    }
  }

  /// Check if verse is highlighted
  bool isHighlighted(VerseReference reference) {
    return _highlights.any((h) => h.reference == reference);
  }

  /// Get highlight color for verse
  HighlightColor? getHighlightColor(VerseReference reference) {
    return getHighlightForVerse(reference)?.color;
  }

  /// Get highlights for a chapter
  Map<int, Highlight> getHighlightsForChapter(String bookId, int chapter) {
    final map = <int, Highlight>{};
    for (final h in _highlights) {
      if (h.reference.bookId == bookId && h.reference.chapter == chapter) {
        map[h.reference.verse] = h;
      }
    }
    return map;
  }

  /// Get notes for a chapter
  Map<int, Note> getNotesForChapter(String bookId, int chapter) {
    final map = <int, Note>{};
    for (final n in _notes) {
      if (n.reference.bookId == bookId && n.reference.chapter == chapter) {
        map[n.reference.verse] = n;
      }
    }
    return map;
  }

  /// Refresh data
  Future<void> refresh() async {
    await _loadData();
  }
}
