import 'package:intl/intl.dart';

/// Utility functions for the Kieli Zhazu app

class AppUtils {
  AppUtils._();

  /// Format a date relative to now (e.g., "Бүгін", "Кеше", "3 күн бұрын")
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) {
          return 'Қазір';
        }
        return '${diff.inMinutes} мин бұрын';
      }
      return '${diff.inHours} сағ бұрын';
    }
    if (diff.inDays == 1) return 'Кеше';
    if (diff.inDays < 7) return '${diff.inDays} күн бұрын';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} апта бұрын';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} ай бұрын';
    return '${(diff.inDays / 365).floor()} жыл бұрын';
  }

  /// Format date as "15 қаңтар 2024"
  static String formatFullDate(DateTime date) {
    final months = [
      'қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым',
      'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Format duration as "2 сағ 15 мин"
  static String formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      return '$hours сағ${minutes > 0 ? ' $minutes мин' : ''}';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes} мин';
    }
    return '${duration.inSeconds} сек';
  }

  /// Truncate text with ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }

  /// Clean verse text (remove markdown artifacts)
  static String cleanVerseText(String text) {
    String cleaned = text;
    
    // Remove markdown bold
    cleaned = cleaned.replaceAll(RegExp(r'\*+'), '');
    
    // Remove markdown links
    cleaned = cleaned.replaceAll(RegExp(r'\[([^\]]*)\]\{[^}]*\}'), r'\1');
    cleaned = cleaned.replaceAll(RegExp(r'\[([^\]]*)\]'), r'\1');
    
    // Remove formatting tags
    cleaned = cleaned.replaceAll(RegExp(r'\{[^}]*\}'), '');
    
    // Normalize whitespace
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');
    
    return cleaned.trim();
  }

  /// Get book testament name in Kazakh
  static String getTestamentName(String testament) {
    switch (testament) {
      case 'taurat':
        return 'Таурат';
      case 'injil':
        return 'Інжіл';
      default:
        return testament;
    }
  }

  /// Check if text contains Kazakh characters
  static bool containsKazakh(String text) {
    // Kazakh-specific characters: Ә, Ғ, Қ, Ң, Ө, Ұ, Ү, Һ, І
    final kazakRegex = RegExp(r'[ӘәҒғҚқҢңӨөҰұҮүҺһІі]');
    return kazakRegex.hasMatch(text);
  }

  /// Normalize Kazakh text for search (handle character variations)
  static String normalizeForSearch(String text) {
    return text
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll('ъ', '')
        .replaceAll('ь', '')
        .trim();
  }
}

/// Extension methods for String
extension StringExtensions on String {
  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if string is numeric
  bool get isNumeric => double.tryParse(this) != null;

  /// Get first N characters
  String take(int n) {
    if (length <= n) return this;
    return substring(0, n);
  }
}

/// Extension methods for DateTime
extension DateTimeExtensions on DateTime {
  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Check if date is in current week
  bool get isThisWeek {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return isAfter(weekAgo);
  }
}

/// Extension methods for Duration
extension DurationExtensions on Duration {
  /// Format as "HH:MM:SS"
  String get formatted {
    final hours = inHours.toString().padLeft(2, '0');
    final minutes = (inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Format as "2h 15m"
  String get shortFormatted {
    if (inHours > 0) {
      return '${inHours}h ${inMinutes % 60}m';
    }
    if (inMinutes > 0) {
      return '${inMinutes}m';
    }
    return '${inSeconds}s';
  }
}
