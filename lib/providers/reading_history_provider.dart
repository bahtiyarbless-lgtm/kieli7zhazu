import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../services/database_service.dart';

/// Provider for managing reading history
class ReadingHistoryProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<ReadingHistoryEntry> _history = [];
  bool _isLoading = true;

  List<ReadingHistoryEntry> get history => _history;
  bool get isLoading => _isLoading;

  /// Get unique recent locations (deduplicated)
  List<ReadingHistoryEntry> get recentLocations {
    final seen = <String>{};
    final unique = <ReadingHistoryEntry>[];
    
    for (final entry in _history) {
      final key = '${entry.reference.bookId}:${entry.reference.chapter}';
      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(entry);
      }
    }
    
    return unique.take(10).toList();
  }

  ReadingHistoryProvider() {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await _databaseService.getReadingHistory(limit: 100);
    } catch (e) {
      _history = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Add entry to history
  Future<void> addEntry(VerseReference reference, {Duration? duration}) async {
    final entry = ReadingHistoryEntry(
      reference: reference,
      timestamp: DateTime.now(),
      duration: duration,
    );

    await _databaseService.addToReadingHistory(entry);
    _history.insert(0, entry);
    
    // Keep only last 100 entries in memory
    if (_history.length > 100) {
      _history = _history.take(100).toList();
    }
    
    notifyListeners();
  }

  /// Get last read position
  Future<VerseReference?> getLastPosition() async {
    final entry = await _databaseService.getLastReadPosition();
    return entry?.reference;
  }

  /// Clear history
  Future<void> clearHistory() async {
    await _databaseService.clearReadingHistory();
    _history = [];
    notifyListeners();
  }

  /// Refresh history
  Future<void> refresh() async {
    await _loadHistory();
  }

  /// Get entries for today
  List<ReadingHistoryEntry> get todayEntries {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    return _history.where((e) => e.timestamp.isAfter(startOfDay)).toList();
  }

  /// Get entries for this week
  List<ReadingHistoryEntry> get weekEntries {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return _history.where((e) => e.timestamp.isAfter(weekAgo)).toList();
  }

  /// Get total reading time for today
  Duration get todayReadingTime {
    return todayEntries
        .where((e) => e.duration != null)
        .fold(Duration.zero, (sum, e) => sum + e.duration!);
  }
}
