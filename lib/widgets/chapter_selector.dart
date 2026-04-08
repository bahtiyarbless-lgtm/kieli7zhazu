import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';

class ChapterSelector extends StatefulWidget {
  const ChapterSelector({super.key});

  @override
  State<ChapterSelector> createState() => _ChapterSelectorState();
}

class _ChapterSelectorState extends State<ChapterSelector> {
  String? _selectedBookId;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    final bible = context.read<BibleProvider>();
    _selectedBookId = bible.currentBookId;
  }

  void _selectBook(String bookId) {
    setState(() {
      _selectedBookId = bookId;
      _currentStep = 1;
    });
  }

  void _selectChapter(int chapter) {
    final bible = context.read<BibleProvider>();
    bible.goToBook(_selectedBookId!);
    bible.goToChapter(chapter);
    Navigator.pop(context);
  }

  void _goBackToBooks() {
    setState(() {
      _currentStep = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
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
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_currentStep == 1)
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: isSepia ? AppTheme.sepiaText : null),
                    onPressed: _goBackToBooks,
                  ),
                Expanded(
                  child: Text(
                    _currentStep == 0
                        ? 'Кітапты таңдаңыз'
                        : bible.getBookById(_selectedBookId!)?.kazakhName ?? '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSepia ? AppTheme.sepiaText : null,
                    ),
                    textAlign: _currentStep == 0 ? TextAlign.center : TextAlign.start,
                  ),
                ),
                if (_currentStep == 1) const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _currentStep == 0
                  ? _buildBooksList(bible, isSepia)
                  : _buildChapterGrid(bible, isSepia),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksList(BibleProvider bible, bool isSepia) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            labelColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey,
            indicatorColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            tabs: const [
              Tab(text: 'Таурат'),
              Tab(text: 'Інжіл'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildBooksGrid(bible.oldTestamentBooks, bible, isSepia),
                _buildBooksGrid(bible.newTestamentBooks, bible, isSepia),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksGrid(List<Book> books, BibleProvider bible, bool isSepia) {
    final primaryColor = isSepia ? AppTheme.sepiaText : AppTheme.primaryColor;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final isCurrent = book.id == bible.currentBookId;

        return InkWell(
          onTap: () => _selectBook(book.id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: isCurrent ? primaryColor.withOpacity(0.15) : primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrent ? primaryColor : primaryColor.withOpacity(0.2),
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  book.abbreviation,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isSepia ? AppTheme.sepiaText : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${book.chapterCount}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isSepia ? AppTheme.sepiaSecondary : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChapterGrid(BibleProvider bible, bool isSepia) {
    final book = bible.getBookById(_selectedBookId!);
    if (book == null) return const SizedBox();

    final primaryColor = isSepia ? AppTheme.sepiaText : AppTheme.primaryColor;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: book.chapterCount,
      itemBuilder: (context, index) {
        final chapterNum = index + 1;
        final isCurrent = _selectedBookId == bible.currentBookId && chapterNum == bible.currentChapter;

        return InkWell(
          onTap: () => _selectChapter(chapterNum),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: isCurrent ? primaryColor : primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: isCurrent ? null : Border.all(color: primaryColor.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                '$chapterNum',
                style: TextStyle(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  fontSize: 16,
                  color: isCurrent ? Colors.white : (isSepia ? AppTheme.sepiaText : null),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
