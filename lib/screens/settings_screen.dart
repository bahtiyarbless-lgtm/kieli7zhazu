import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;

    return Scaffold(
      backgroundColor: isSepia ? AppTheme.sepiaBackground : null,
      appBar: AppBar(
        backgroundColor: isSepia ? AppTheme.sepiaSurface : null,
        title: Text(
          'Баптаулар',
          style: TextStyle(
            color: isSepia ? AppTheme.sepiaText : null,
          ),
        ),
      ),
      body: ListView(
        children: [
          // Theme Section
          _SectionHeader(title: 'Сыртқы түрі', isSepia: isSepia),
          _ThemeSelector(settings: settings, isSepia: isSepia),
          
          const Divider(height: 32),

          // Reading Section
          _SectionHeader(title: 'Оқу', isSepia: isSepia),
          
          // Font Family
          ListTile(
            leading: Icon(
              Icons.font_download,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Қаріп',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Text(
              SettingsProvider.getFontDisplayName(settings.fontFamily),
              style: TextStyle(color: isSepia ? AppTheme.sepiaSecondary : null),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: isSepia ? AppTheme.sepiaSecondary : null,
            ),
            onTap: () => _showFontSelector(context, settings),
          ),

          // Font Size
          ListTile(
            leading: Icon(
              Icons.text_fields,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Мәтін өлшемі',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Slider(
              value: settings.fontScale,
              min: 0.8,
              max: 2.0,
              divisions: 12,
              label: '${(settings.fontScale * 100).round()}%',
              onChanged: (value) => settings.setFontScale(value),
              activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
          ),

          // Line Spacing
          ListTile(
            leading: Icon(
              Icons.format_line_spacing,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Жол аралығы',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Slider(
              value: settings.lineSpacing,
              min: 1.0,
              max: 2.5,
              divisions: 15,
              label: settings.lineSpacing.toStringAsFixed(1),
              onChanged: (value) => settings.setLineSpacing(value),
              activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
          ),

          // Show Verse Numbers
          SwitchListTile(
            secondary: Icon(
              Icons.format_list_numbered,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Аят нөмірлерін көрсету',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            value: settings.showVerseNumbers,
            onChanged: (value) => settings.setShowVerseNumbers(value),
            activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          ),

          // Continuous Scrolling
          SwitchListTile(
            secondary: Icon(
              Icons.swap_vert,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Үздіксіз айналдыру',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Text(
              'Тараулар арасында автоматты өту',
              style: TextStyle(color: isSepia ? AppTheme.sepiaSecondary : Colors.grey),
            ),
            value: settings.continuousScrolling,
            onChanged: (value) => settings.setContinuousScrolling(value),
            activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          ),

          const Divider(height: 32),

          // About Section
          _SectionHeader(title: 'Қолданба туралы', isSepia: isSepia),
          
          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Нұсқа',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Text(
              '1.0.0',
              style: TextStyle(color: isSepia ? AppTheme.sepiaSecondary : null),
            ),
          ),

          ListTile(
            leading: Icon(
              Icons.translate,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Аударма',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Text(
              'Қазақша аударма - 2008',
              style: TextStyle(color: isSepia ? AppTheme.sepiaSecondary : null),
            ),
          ),

          ListTile(
            leading: Icon(
              Icons.book,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
            title: Text(
              'Кітаптар саны',
              style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
            ),
            subtitle: Text(
              '66 кітап (Таурат: 39, Інжіл: 27)',
              style: TextStyle(color: isSepia ? AppTheme.sepiaSecondary : null),
            ),
          ),

          const SizedBox(height: 32),

          // Copyright
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '© 2024 Киелі Жазу App\nБарлық құқықтар қорғалған',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFontSelector(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Қаріпті таңдаңыз',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...SettingsProvider.availableFonts.map((font) {
              final isSelected = settings.fontFamily == font;
              return ListTile(
                leading: Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppTheme.primaryColor : Colors.grey,
                ),
                title: Text(
                  SettingsProvider.getFontDisplayName(font),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  settings.setFontFamily(font);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isSepia;

  const _SectionHeader({
    required this.title,
    required this.isSepia,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isSepia ? AppTheme.sepiaSecondary : Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  final SettingsProvider settings;
  final bool isSepia;

  const _ThemeSelector({
    required this.settings,
    required this.isSepia,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: AppThemeMode.values.map((mode) {
          final isSelected = settings.appThemeMode == mode;
          return _ThemeOption(
            mode: mode,
            isSelected: isSelected,
            onTap: () => settings.setThemeMode(mode),
          );
        }).toList(),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final AppThemeMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color iconColor;
    IconData icon;

    switch (mode) {
      case AppThemeMode.light:
        backgroundColor = Colors.white;
        iconColor = Colors.orange;
        icon = Icons.wb_sunny;
        break;
      case AppThemeMode.dark:
        backgroundColor = const Color(0xFF2D2D2D);
        iconColor = Colors.blueGrey;
        icon = Icons.nights_stay;
        break;
      case AppThemeMode.sepia:
        backgroundColor = AppTheme.sepiaBackground;
        iconColor = AppTheme.sepiaText;
        icon = Icons.auto_stories;
        break;
      case AppThemeMode.amoled:
        backgroundColor = Colors.black;
        iconColor = Colors.purple;
        icon = Icons.dark_mode;
        break;
      case AppThemeMode.system:
        backgroundColor = Colors.grey[300]!;
        iconColor = Colors.grey[700]!;
        icon = Icons.settings_suggest;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.primaryColor : Colors.grey.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            SettingsProvider.getThemeDisplayName(mode),
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppTheme.primaryColor : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
