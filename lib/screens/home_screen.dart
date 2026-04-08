import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bible_provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';
import 'reader_screen.dart';
import 'books_screen.dart';
import 'search_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ReaderScreen(),
    const BooksScreen(),
    const SearchScreen(),
    const BookmarksScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isSepia 
              ? AppTheme.sepiaSurface 
              : Theme.of(context).bottomNavigationBarTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.chrome_reader_mode_outlined,
                  activeIcon: Icons.chrome_reader_mode,
                  label: 'Оқу',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.library_books_outlined,
                  activeIcon: Icons.library_books,
                  label: 'Кітаптар',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.search_outlined,
                  activeIcon: Icons.search,
                  label: 'Іздеу',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.bookmark_outline,
                  activeIcon: Icons.bookmark,
                  label: 'Бетбелгілер',
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: 'Баптау',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isActive = _currentIndex == index;
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color activeColor;
    Color inactiveColor;

    if (isSepia) {
      activeColor = AppTheme.sepiaText;
      inactiveColor = AppTheme.sepiaSecondary.withOpacity(0.6);
    } else if (isDark) {
      activeColor = AppTheme.primaryLight;
      inactiveColor = Colors.grey;
    } else {
      activeColor = AppTheme.primaryColor;
      inactiveColor = Colors.grey;
    }

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? activeColor : inactiveColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
