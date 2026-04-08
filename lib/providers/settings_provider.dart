import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme mode options
enum AppThemeMode {
  light,
  dark,
  sepia,
  amoled,
  system,
}

/// Provider for managing app settings
class SettingsProvider extends ChangeNotifier {
  // Keys for SharedPreferences
  static const _keyTheme = 'theme_mode';
  static const _keyFontFamily = 'font_family';
  static const _keyFontScale = 'font_scale';
  static const _keyLineSpacing = 'line_spacing';
  static const _keyShowVerseNumbers = 'show_verse_numbers';
  static const _keyContinuousScrolling = 'continuous_scrolling';
  static const _keyLastBook = 'last_book';
  static const _keyLastChapter = 'last_chapter';
  static const _keyLastVerse = 'last_verse';

  SharedPreferences? _prefs;

  // Settings with defaults
  AppThemeMode _appThemeMode = AppThemeMode.system;
  String _fontFamily = 'NotoSerif';
  double _fontScale = 1.0;
  double _lineSpacing = 1.5;
  bool _showVerseNumbers = true;
  bool _continuousScrolling = true;
  String? _lastBook;
  int _lastChapter = 1;
  int _lastVerse = 1;

  // Getters
  AppThemeMode get appThemeMode => _appThemeMode;
  String get fontFamily => _fontFamily;
  double get fontScale => _fontScale;
  double get lineSpacing => _lineSpacing;
  bool get showVerseNumbers => _showVerseNumbers;
  bool get continuousScrolling => _continuousScrolling;
  String? get lastBook => _lastBook;
  int get lastChapter => _lastChapter;
  int get lastVerse => _lastVerse;

  /// Convert AppThemeMode to Flutter ThemeMode
  ThemeMode get themeMode {
    switch (_appThemeMode) {
      case AppThemeMode.light:
      case AppThemeMode.sepia:
        return ThemeMode.light;
      case AppThemeMode.dark:
      case AppThemeMode.amoled:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  /// Check if using sepia theme
  bool get isSepia => _appThemeMode == AppThemeMode.sepia;

  /// Check if using AMOLED dark theme
  bool get isAmoled => _appThemeMode == AppThemeMode.amoled;

  /// Initialize settings from SharedPreferences
  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();

    _appThemeMode = AppThemeMode.values[_prefs!.getInt(_keyTheme) ?? 4];
    _fontFamily = _prefs!.getString(_keyFontFamily) ?? 'NotoSerif';
    _fontScale = _prefs!.getDouble(_keyFontScale) ?? 1.0;
    _lineSpacing = _prefs!.getDouble(_keyLineSpacing) ?? 1.5;
    _showVerseNumbers = _prefs!.getBool(_keyShowVerseNumbers) ?? true;
    _continuousScrolling = _prefs!.getBool(_keyContinuousScrolling) ?? true;
    _lastBook = _prefs!.getString(_keyLastBook);
    _lastChapter = _prefs!.getInt(_keyLastChapter) ?? 1;
    _lastVerse = _prefs!.getInt(_keyLastVerse) ?? 1;

    notifyListeners();
  }

  /// Set theme mode
  Future<void> setThemeMode(AppThemeMode mode) async {
    _appThemeMode = mode;
    await _prefs?.setInt(_keyTheme, mode.index);
    notifyListeners();
  }

  /// Set font family
  Future<void> setFontFamily(String family) async {
    _fontFamily = family;
    await _prefs?.setString(_keyFontFamily, family);
    notifyListeners();
  }

  /// Set font scale (0.8 - 2.0)
  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.8, 2.0);
    await _prefs?.setDouble(_keyFontScale, _fontScale);
    notifyListeners();
  }

  /// Set line spacing (1.0 - 2.5)
  Future<void> setLineSpacing(double spacing) async {
    _lineSpacing = spacing.clamp(1.0, 2.5);
    await _prefs?.setDouble(_keyLineSpacing, _lineSpacing);
    notifyListeners();
  }

  /// Toggle verse numbers display
  Future<void> setShowVerseNumbers(bool show) async {
    _showVerseNumbers = show;
    await _prefs?.setBool(_keyShowVerseNumbers, show);
    notifyListeners();
  }

  /// Toggle continuous scrolling
  Future<void> setContinuousScrolling(bool enabled) async {
    _continuousScrolling = enabled;
    await _prefs?.setBool(_keyContinuousScrolling, enabled);
    notifyListeners();
  }

  /// Save last reading position
  Future<void> saveLastPosition(String bookId, int chapter, int verse) async {
    _lastBook = bookId;
    _lastChapter = chapter;
    _lastVerse = verse;
    await _prefs?.setString(_keyLastBook, bookId);
    await _prefs?.setInt(_keyLastChapter, chapter);
    await _prefs?.setInt(_keyLastVerse, verse);
  }

  /// Get sepia background color
  Color get sepiaBackground => const Color(0xFFF4ECD8);

  /// Get sepia text color
  Color get sepiaTextColor => const Color(0xFF5D4037);

  /// Get available font families
  static List<String> get availableFonts => [
    'NotoSerif',
    'NotoSans',
    'Roboto',
    'Georgia',
  ];

  /// Get localized font name
  static String getFontDisplayName(String fontFamily) {
    switch (fontFamily) {
      case 'NotoSerif':
        return 'Noto Serif (Классикалық)';
      case 'NotoSans':
        return 'Noto Sans (Заманауи)';
      case 'Roboto':
        return 'Roboto';
      case 'Georgia':
        return 'Georgia';
      default:
        return fontFamily;
    }
  }

  /// Get theme display name
  static String getThemeDisplayName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'Ашық';
      case AppThemeMode.dark:
        return 'Қараңғы';
      case AppThemeMode.sepia:
        return 'Сепия';
      case AppThemeMode.amoled:
        return 'AMOLED қара';
      case AppThemeMode.system:
        return 'Жүйе';
    }
  }
}
