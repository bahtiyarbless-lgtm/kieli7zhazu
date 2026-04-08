/// Application constants for Kieli Zhazu

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Киелі Жазу';
  static const String appNameLatin = 'Kieli Zhazu';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String translationYear = '2008';

  // Bible Structure
  static const int oldTestamentBookCount = 39;
  static const int newTestamentBookCount = 27;
  static const int totalBookCount = 66;

  // Default Settings
  static const double defaultFontScale = 1.0;
  static const double minFontScale = 0.8;
  static const double maxFontScale = 2.0;
  static const double defaultLineSpacing = 1.5;
  static const double minLineSpacing = 1.0;
  static const double maxLineSpacing = 2.5;
  static const String defaultFontFamily = 'NotoSerif';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Search
  static const int maxSearchResults = 100;
  static const int maxSearchHistoryItems = 10;
  static const int searchDebounceMs = 300;

  // Reading History
  static const int maxHistoryItems = 100;
  static const int recentLocationsLimit = 10;

  // UI
  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  static const double iconSize = 24.0;
  static const double smallIconSize = 18.0;

  // Padding
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // API/Storage Keys
  static const String bibleDataAsset = 'assets/data/bible.json';
  static const String databaseName = 'kieli_zhazu.db';
  static const int databaseVersion = 1;
}

/// Kazakh Bible book abbreviations and names
class BibleBooks {
  BibleBooks._();

  // Old Testament (Таурат)
  static const Map<String, String> oldTestament = {
    'gen': 'Жаратылыс',
    'exo': 'Мысырдан шығу',
    'lev': 'Левит',
    'num': 'Сандар',
    'deu': 'Екінші заң',
    'jos': 'Иешуа Навин',
    'jdg': 'Соттар',
    'rut': 'Руфь',
    '1sa': 'Бірінші Патшалар',
    '2sa': 'Екінші Патшалар',
    '1ki': 'Үшінші Патшалар',
    '2ki': 'Төртінші Патшалар',
    '1ch': 'Бірінші Шежірелер',
    '2ch': 'Екінші Шежірелер',
    'ezr': 'Ездра',
    'neh': 'Неемия',
    'est': 'Есфирь',
    'job': 'Иов',
    'psa': 'Забурлар',
    'pro': 'Нақыл сөздер',
    'ecc': 'Уағыздаушы',
    'son': 'Сүлейменнің әні',
    'isa': 'Исаия',
    'jer': 'Иеремия',
    'lam': 'Жоқтау',
    'eze': 'Иезекииль',
    'dan': 'Даниил',
    'hos': 'Осия',
    'joe': 'Иоиль',
    'amo': 'Амос',
    'oba': 'Авдий',
    'jon': 'Иона',
    'mic': 'Михей',
    'nah': 'Наум',
    'hab': 'Аввакум',
    'zep': 'Софоний',
    'hag': 'Аггей',
    'zec': 'Захария',
    'mal': 'Малахия',
  };

  // New Testament (Інжіл)
  static const Map<String, String> newTestament = {
    'mat': 'Матфей',
    'mar': 'Марк',
    'luk': 'Лука',
    'joh': 'Жохан',
    'act': 'Апостолдар',
    'rom': 'Римдіктер',
    '1co': 'Бірінші Коринфтіктер',
    '2co': 'Екінші Коринфтіктер',
    'gal': 'Галаттар',
    'eph': 'Ефестіктер',
    'phi': 'Филипптіктер',
    'col': 'Колосстықтар',
    '1th': 'Бірінші Фессалоникалықтар',
    '2th': 'Екінші Фессалоникалықтар',
    '1ti': 'Бірінші Тимофей',
    '2ti': 'Екінші Тимофей',
    'tit': 'Тит',
    'phm': 'Филимон',
    'heb': 'Еврейлер',
    'jam': 'Иаков',
    '1pe': 'Бірінші Петр',
    '2pe': 'Екінші Петр',
    '1jo': 'Бірінші Жохан',
    '2jo': 'Екінші Жохан',
    '3jo': 'Үшінші Жохан',
    'jud': 'Иуда',
    'rev': 'Аян',
  };

  /// Get book name by ID
  static String? getBookName(String bookId) {
    return oldTestament[bookId] ?? newTestament[bookId];
  }

  /// Check if book is Old Testament
  static bool isOldTestament(String bookId) {
    return oldTestament.containsKey(bookId);
  }

  /// Check if book is New Testament
  static bool isNewTestament(String bookId) {
    return newTestament.containsKey(bookId);
  }
}

/// UI Strings in Kazakh
class KazakhStrings {
  KazakhStrings._();

  // Navigation
  static const String read = 'Оқу';
  static const String books = 'Кітаптар';
  static const String search = 'Іздеу';
  static const String bookmarks = 'Бетбелгілер';
  static const String settings = 'Баптаулар';

  // Testament names
  static const String oldTestament = 'Таурат';
  static const String newTestament = 'Інжіл';

  // Actions
  static const String next = 'Келесі';
  static const String previous = 'Алдыңғы';
  static const String chapter = 'тарау';
  static const String verse = 'аят';
  static const String copy = 'Көшіру';
  static const String share = 'Бөлісу';
  static const String bookmark = 'Бетбелгілеу';
  static const String highlight = 'Бояу';
  static const String cancel = 'Болдырмау';
  static const String save = 'Сақтау';
  static const String delete = 'Жою';
  static const String clear = 'Тазалау';

  // Settings
  static const String appearance = 'Сыртқы түрі';
  static const String reading = 'Оқу';
  static const String font = 'Қаріп';
  static const String fontSize = 'Мәтін өлшемі';
  static const String lineSpacing = 'Жол аралығы';
  static const String showVerseNumbers = 'Аят нөмірлерін көрсету';
  static const String continuousScrolling = 'Үздіксіз айналдыру';
  static const String aboutApp = 'Қолданба туралы';
  static const String version = 'Нұсқа';
  static const String translation = 'Аударма';

  // Themes
  static const String lightTheme = 'Ашық';
  static const String darkTheme = 'Қараңғы';
  static const String sepiaTheme = 'Сепия';
  static const String amoledTheme = 'AMOLED қара';
  static const String systemTheme = 'Жүйе';

  // Messages
  static const String loading = 'Жүктелуде...';
  static const String noResults = 'Нәтиже табылмады';
  static const String noBookmarks = 'Бетбелгілер жоқ';
  static const String noHighlights = 'Боялған аяттар жоқ';
  static const String noNotes = 'Жазбалар жоқ';
  static const String noHistory = 'Оқу тарихы жоқ';
  static const String copied = 'Көшірілді';
  static const String bookmarked = 'Бетбелгіленді';

  // Search
  static const String searchPlaceholder = 'Іздеу...';
  static const String recentSearches = 'Соңғы іздеулер';
  static const String suggestedSearches = 'Ұсынылатын іздеулер';
  static const String resultsFound = 'нәтиже табылды';

  // Time
  static const String today = 'Бүгін';
  static const String yesterday = 'Кеше';
  static const String daysAgo = 'күн бұрын';
  static const String weeksAgo = 'апта бұрын';
  static const String monthsAgo = 'ай бұрын';
  static const String now = 'Қазір';

  // Colors
  static const String yellow = 'Сары';
  static const String green = 'Жасыл';
  static const String blue = 'Көк';
  static const String pink = 'Қызғылт';
  static const String orange = 'Қызғылт сары';
  static const String purple = 'Күлгін';
  static const String selectColor = 'Түсті таңдаңыз';
}
