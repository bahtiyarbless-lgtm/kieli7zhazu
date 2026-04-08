import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App-wide theme configuration
class AppTheme {
  // Brand Colors
  static const Color primaryColor = Color(0xFF1E3A5F);
  static const Color primaryLight = Color(0xFF4A6FA5);
  static const Color primaryDark = Color(0xFF0D1F33);
  static const Color accentColor = Color(0xFFD4AF37);
  static const Color accentLight = Color(0xFFE8D078);

  // Sepia Theme Colors
  static const Color sepiaBackground = Color(0xFFF4ECD8);
  static const Color sepiaSurface = Color(0xFFFAF6ED);
  static const Color sepiaText = Color(0xFF5D4037);
  static const Color sepiaSecondary = Color(0xFF8D6E63);

  // AMOLED Theme Colors
  static const Color amoledBackground = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF121212);
  static const Color amoledCard = Color(0xFF1E1E1E);

  /// Light Theme
  static ThemeData lightTheme(String fontFamily) {
    final baseTextTheme = _getTextTheme(fontFamily);
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: Colors.black87,
      ),
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: Colors.black87,
        displayColor: Colors.black87,
      ),
      iconTheme: const IconThemeData(
        color: primaryColor,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
        thickness: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.grey[200],
        selectedColor: primaryLight.withOpacity(0.3),
        labelStyle: baseTextTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Dark Theme
  static ThemeData darkTheme(String fontFamily) {
    final baseTextTheme = _getTextTheme(fontFamily);
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primaryLight,
        secondary: accentLight,
        surface: const Color(0xFF1E1E1E),
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: const Color(0xFF2D2D2D),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      iconTheme: const IconThemeData(
        color: primaryLight,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3D3D3D),
        thickness: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: primaryLight,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryLight,
        foregroundColor: Colors.black,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2D2D2D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryLight,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF2D2D2D),
        selectedColor: primaryLight.withOpacity(0.3),
        labelStyle: baseTextTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Get sepia color scheme for reading
  static ColorScheme get sepiaColorScheme => const ColorScheme.light(
    primary: Color(0xFF5D4037),
    secondary: Color(0xFFD4AF37),
    surface: sepiaSurface,
    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onSurface: sepiaText,
  );

  /// Get AMOLED color scheme
  static ColorScheme get amoledColorScheme => const ColorScheme.dark(
    primary: primaryLight,
    secondary: accentLight,
    surface: amoledSurface,
    onPrimary: Colors.black,
    onSecondary: Colors.black,
    onSurface: Colors.white,
  );

  /// Get text theme based on font family
  static TextTheme _getTextTheme(String fontFamily) {
    TextTheme baseTheme;
    
    switch (fontFamily) {
      case 'NotoSerif':
        baseTheme = GoogleFonts.notoSerifTextTheme();
        break;
      case 'NotoSans':
        baseTheme = GoogleFonts.notoSansTextTheme();
        break;
      case 'Roboto':
        baseTheme = GoogleFonts.robotoTextTheme();
        break;
      case 'Georgia':
        // Georgia is a system font, use default
        baseTheme = const TextTheme();
        break;
      default:
        baseTheme = GoogleFonts.notoSerifTextTheme();
    }

    return baseTheme.copyWith(
      displayLarge: baseTheme.displayLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: baseTheme.displayMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: baseTheme.displaySmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      headlineLarge: baseTheme.headlineLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: baseTheme.headlineMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: baseTheme.headlineSmall?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: baseTheme.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: baseTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: baseTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: baseTheme.bodyLarge?.copyWith(
        fontSize: 18,
        height: 1.6,
      ),
      bodyMedium: baseTheme.bodyMedium?.copyWith(
        fontSize: 16,
        height: 1.5,
      ),
      bodySmall: baseTheme.bodySmall?.copyWith(
        fontSize: 14,
        height: 1.4,
      ),
      labelLarge: baseTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: baseTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: baseTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// Reading text style for verses
  static TextStyle getVerseTextStyle(BuildContext context, {
    required double fontSize,
    required double lineHeight,
    bool isSepia = false,
    bool isAmoled = false,
  }) {
    final theme = Theme.of(context);
    Color textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    
    if (isSepia) {
      textColor = sepiaText;
    } else if (isAmoled) {
      textColor = Colors.white.withOpacity(0.95);
    }

    return theme.textTheme.bodyLarge?.copyWith(
      fontSize: fontSize,
      height: lineHeight,
      color: textColor,
      letterSpacing: 0.3,
    ) ?? TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: textColor,
    );
  }

  /// Verse number style
  static TextStyle getVerseNumberStyle(BuildContext context, {
    bool isSepia = false,
    bool isAmoled = false,
  }) {
    Color color = primaryColor;
    
    if (isSepia) {
      color = sepiaSecondary;
    } else if (isAmoled) {
      color = primaryLight;
    } else if (Theme.of(context).brightness == Brightness.dark) {
      color = primaryLight;
    }

    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: color,
      letterSpacing: 0.5,
    );
  }
}
