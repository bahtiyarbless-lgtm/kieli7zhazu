import 'package:flutter/material.dart';
import 'bible_models.dart';

/// Bookmark model for saving favorite verses
class Bookmark {
  final String id;
  final VerseReference reference;
  final String? label;
  final DateTime createdAt;
  final String? folder;

  Bookmark({
    required this.id,
    required this.reference,
    this.label,
    required this.createdAt,
    this.folder,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] ?? '',
      reference: VerseReference.fromString(json['reference'] ?? ''),
      label: json['label'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      folder: json['folder'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'reference': reference.toString(),
    'label': label,
    'created_at': createdAt.toIso8601String(),
    'folder': folder,
  };

  Bookmark copyWith({
    String? id,
    VerseReference? reference,
    String? label,
    DateTime? createdAt,
    String? folder,
  }) {
    return Bookmark(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      folder: folder ?? this.folder,
    );
  }
}

/// Highlight colors enum
enum HighlightColor {
  yellow(Color(0xFFFFF59D), 'Сары'),
  green(Color(0xFFA5D6A7), 'Жасыл'),
  blue(Color(0xFF90CAF9), 'Көк'),
  pink(Color(0xFFF48FB1), 'Қызғылт'),
  orange(Color(0xFFFFCC80), 'Қызғылт сары'),
  purple(Color(0xFFCE93D8), 'Күлгін');

  final Color color;
  final String kazakhName;

  const HighlightColor(this.color, this.kazakhName);

  static HighlightColor fromString(String name) {
    return HighlightColor.values.firstWhere(
      (c) => c.name == name,
      orElse: () => HighlightColor.yellow,
    );
  }
}

/// Verse highlight model
class Highlight {
  final String id;
  final VerseReference reference;
  final HighlightColor color;
  final DateTime createdAt;

  Highlight({
    required this.id,
    required this.reference,
    required this.color,
    required this.createdAt,
  });

  factory Highlight.fromJson(Map<String, dynamic> json) {
    return Highlight(
      id: json['id'] ?? '',
      reference: VerseReference.fromString(json['reference'] ?? ''),
      color: HighlightColor.fromString(json['color'] ?? 'yellow'),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'reference': reference.toString(),
    'color': color.name,
    'created_at': createdAt.toIso8601String(),
  };

  Highlight copyWith({
    String? id,
    VerseReference? reference,
    HighlightColor? color,
    DateTime? createdAt,
  }) {
    return Highlight(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Personal note model
class Note {
  final String id;
  final VerseReference reference;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.reference,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] ?? '',
      reference: VerseReference.fromString(json['reference'] ?? ''),
      content: json['content'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'reference': reference.toString(),
    'content': content,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Note copyWith({
    String? id,
    VerseReference? reference,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Reading history entry
class ReadingHistoryEntry {
  final VerseReference reference;
  final DateTime timestamp;
  final Duration? duration;

  ReadingHistoryEntry({
    required this.reference,
    required this.timestamp,
    this.duration,
  });

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ReadingHistoryEntry(
      reference: VerseReference.fromString(json['reference'] ?? ''),
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      duration: json['duration_seconds'] != null
          ? Duration(seconds: json['duration_seconds'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'reference': reference.toString(),
    'timestamp': timestamp.toIso8601String(),
    'duration_seconds': duration?.inSeconds,
  };
}

/// Search result model
class SearchResult {
  final VerseReference reference;
  final String bookName;
  final String verseText;
  final String matchedText;
  final int matchStart;
  final int matchEnd;

  SearchResult({
    required this.reference,
    required this.bookName,
    required this.verseText,
    required this.matchedText,
    required this.matchStart,
    required this.matchEnd,
  });

  /// Get formatted reference string like "Жаратылыс 1:1"
  String get formattedReference => '$bookName ${reference.chapter}:${reference.verse}';
}

/// Reading plan model
class ReadingPlan {
  final String id;
  final String name;
  final String description;
  final List<DailyReading> readings;
  final int currentDay;
  final DateTime startDate;

  ReadingPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.readings,
    required this.currentDay,
    required this.startDate,
  });

  factory ReadingPlan.fromJson(Map<String, dynamic> json) {
    final readingsJson = json['readings'] as List? ?? [];
    return ReadingPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      readings: readingsJson.map((r) => DailyReading.fromJson(r)).toList(),
      currentDay: json['current_day'] ?? 0,
      startDate: DateTime.tryParse(json['start_date'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'readings': readings.map((r) => r.toJson()).toList(),
    'current_day': currentDay,
    'start_date': startDate.toIso8601String(),
  };

  /// Get progress percentage
  double get progress => readings.isEmpty ? 0 : currentDay / readings.length;
}

/// Daily reading portion
class DailyReading {
  final int day;
  final List<VerseRange> ranges;
  final bool completed;

  DailyReading({
    required this.day,
    required this.ranges,
    this.completed = false,
  });

  factory DailyReading.fromJson(Map<String, dynamic> json) {
    final rangesJson = json['ranges'] as List? ?? [];
    return DailyReading(
      day: json['day'] ?? 0,
      ranges: rangesJson.map((r) => VerseRange.fromJson(r)).toList(),
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'day': day,
    'ranges': ranges.map((r) => r.toJson()).toList(),
    'completed': completed,
  };
}

/// Range of verses (e.g., Genesis 1:1-31)
class VerseRange {
  final VerseReference start;
  final VerseReference end;

  VerseRange({
    required this.start,
    required this.end,
  });

  factory VerseRange.fromJson(Map<String, dynamic> json) {
    return VerseRange(
      start: VerseReference.fromString(json['start'] ?? ''),
      end: VerseReference.fromString(json['end'] ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'start': start.toString(),
    'end': end.toString(),
  };

  /// Get formatted string like "Genesis 1:1-31"
  String get formatted {
    if (start.bookId == end.bookId && start.chapter == end.chapter) {
      return '${start.bookId.toUpperCase()} ${start.chapter}:${start.verse}-${end.verse}';
    }
    return '${start.bookId.toUpperCase()} ${start.chapter}:${start.verse} - ${end.bookId.toUpperCase()} ${end.chapter}:${end.verse}';
  }
}
