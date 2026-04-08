import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';

class ReadingSettingsSheet extends StatelessWidget {
  const ReadingSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;
    final isAmoled = settings.isAmoled;

    Color bgColor;
    if (isSepia) {
      bgColor = AppTheme.sepiaSurface;
    } else if (isAmoled) {
      bgColor = AppTheme.amoledSurface;
    } else {
      bgColor = Theme.of(context).scaffoldBackgroundColor;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Оқу баптаулары',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isSepia ? AppTheme.sepiaText : null,
              ),
            ),
          ),

          // Theme selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ThemePicker(settings: settings),
          ),

          const SizedBox(height: 24),

          // Font size
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Мәтін өлшемі',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSepia ? AppTheme.sepiaText : null,
                      ),
                    ),
                    Text(
                      '${(settings.fontScale * 100).round()}%',
                      style: TextStyle(
                        color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.text_decrease,
                      size: 18,
                      color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                    ),
                    Expanded(
                      child: Slider(
                        value: settings.fontScale,
                        min: 0.8,
                        max: 2.0,
                        divisions: 12,
                        onChanged: (value) => settings.setFontScale(value),
                        activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                      ),
                    ),
                    Icon(
                      Icons.text_increase,
                      size: 18,
                      color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Line spacing
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Жол аралығы',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSepia ? AppTheme.sepiaText : null,
                      ),
                    ),
                    Text(
                      settings.lineSpacing.toStringAsFixed(1),
                      style: TextStyle(
                        color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.density_small,
                      size: 18,
                      color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                    ),
                    Expanded(
                      child: Slider(
                        value: settings.lineSpacing,
                        min: 1.0,
                        max: 2.5,
                        divisions: 15,
                        onChanged: (value) => settings.setLineSpacing(value),
                        activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                      ),
                    ),
                    Icon(
                      Icons.density_large,
                      size: 18,
                      color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Toggle options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(
                    'Аят нөмірлерін көрсету',
                    style: TextStyle(
                      color: isSepia ? AppTheme.sepiaText : null,
                    ),
                  ),
                  value: settings.showVerseNumbers,
                  onChanged: (value) => settings.setShowVerseNumbers(value),
                  activeColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                  dense: true,
                ),
              ],
            ),
          ),

          // Preview
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSepia
                  ? AppTheme.sepiaBackground
                  : isAmoled
                      ? AppTheme.amoledBackground
                      : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.withOpacity(0.2),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (settings.showVerseNumbers)
                  Text(
                    '1 ',
                    style: TextStyle(
                      fontSize: 14 * settings.fontScale,
                      fontWeight: FontWeight.bold,
                      color: isSepia
                          ? AppTheme.sepiaSecondary
                          : isAmoled
                              ? AppTheme.primaryLight
                              : AppTheme.primaryColor,
                    ),
                  ),
                Expanded(
                  child: Text(
                    'Әуелде Құдай аспан мен жерді жаратты.',
                    style: TextStyle(
                      fontSize: 18 * settings.fontScale,
                      height: settings.lineSpacing,
                      color: isSepia
                          ? AppTheme.sepiaText
                          : isAmoled
                              ? Colors.white.withOpacity(0.95)
                              : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  final SettingsProvider settings;

  const _ThemePicker({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ThemeButton(
          label: 'Ашық',
          icon: Icons.wb_sunny_outlined,
          backgroundColor: Colors.white,
          isSelected: settings.appThemeMode == AppThemeMode.light,
          onTap: () => settings.setThemeMode(AppThemeMode.light),
        ),
        _ThemeButton(
          label: 'Қараңғы',
          icon: Icons.nights_stay_outlined,
          backgroundColor: const Color(0xFF2D2D2D),
          iconColor: Colors.white,
          isSelected: settings.appThemeMode == AppThemeMode.dark,
          onTap: () => settings.setThemeMode(AppThemeMode.dark),
        ),
        _ThemeButton(
          label: 'Сепия',
          icon: Icons.auto_stories_outlined,
          backgroundColor: AppTheme.sepiaBackground,
          iconColor: AppTheme.sepiaText,
          isSelected: settings.appThemeMode == AppThemeMode.sepia,
          onTap: () => settings.setThemeMode(AppThemeMode.sepia),
        ),
        _ThemeButton(
          label: 'AMOLED',
          icon: Icons.dark_mode_outlined,
          backgroundColor: Colors.black,
          iconColor: Colors.white,
          isSelected: settings.appThemeMode == AppThemeMode.amoled,
          onTap: () => settings.setThemeMode(AppThemeMode.amoled),
        ),
      ],
    );
  }
}

class _ThemeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color? iconColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    this.iconColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
                color: isSelected
                    ? AppTheme.primaryColor
                    : Colors.grey.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: iconColor ?? Colors.grey[700],
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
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
