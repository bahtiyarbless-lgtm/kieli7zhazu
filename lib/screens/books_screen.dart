import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;

    final oldTestament = bible.oldTestamentBooks;
    final newTestament = bible.newTestamentBooks;

    return Scaffold(
      backgroundColor: isSepia ? AppTheme.sepiaBackground : null,
      appBar: AppBar(
        backgroundColor: isSepia ? AppTheme.sepiaSurface : null,
        title: Text(
          'Кітаптар',
          style: TextStyle(color: isSepia ? AppTheme.sepiaText : null),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Таурат'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${oldTestament.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Інжіл'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${newTestament.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBooksList(oldTestament, bible, isSepia),
          _buildBooksList(newTestament, bible, isSepia),
        ],
      ),
    );
  }

  Widget _buildBooksList(List<Book> books, BibleProvider bible, bool isSepia) {
    if (books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books_outlined, size: 64, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Кітаптар жүктелуде...', style: TextStyle(fontSize: 16, color: Colors.grey.withOpacity(0.8))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final isCurrentBook = book.id == bible.currentBookId;

        return _BookListItem(
          book: book,
          isCurrentBook: isCurrentBook,
          isSepia: isSepia,
          onTap: () => _onBookSelected(book, bible),
        );
      },
    );
  }

  void _onBookSelected(Book book, BibleProvider bible) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChapterGrid(
        book: book,
        currentChapter: book.id == bible.currentBookId ? bible.currentChapter : 0,
        onChapterSelected: (chapter) {
          Navigator.pop(context);
          bible.goToBook(book.id);
          bible.goToChapter(chapter);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _BookListItem extends StatelessWidget {
  final Book book;
  final bool isCurrentBook;
  final bool isSepia;
  final VoidCallback onTap;

  const _BookListItem({
    required this.book,
    required this.isCurrentBook,
    required this.isSepia,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = isSepia ? AppTheme.sepiaText : AppTheme.primaryColor;

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isCurrentBook
              ? primaryColor.withOpacity(0.15)
              : (isSepia ? AppTheme.sepiaSurface : Colors.grey.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            book.abbreviation,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isCurrentBook ? primaryColor : (isSepia ? AppTheme.sepiaSecondary : Colors.grey[600]),
            ),
          ),
        ),
      ),
      title: Text(
        book.kazakhName,
        style: TextStyle(
          fontWeight: isCurrentBook ? FontWeight.bold : FontWeight.normal,
          color: isSepia ? AppTheme.sepiaText : null,
        ),
      ),
      subtitle: Text(
        '${book.chapterCount} тарау',
        style: TextStyle(fontSize: 13, color: isSepia ? AppTheme.sepiaSecondary : Colors.grey),
      ),
      trailing: Icon(Icons.chevron_right, color: isSepia ? AppTheme.sepiaSecondary : Colors.grey),
    );
  }
}

class _ChapterGrid extends StatelessWidget {
  final Book book;
  final int currentChapter;
  final Function(int) onChapterSelected;

  const _ChapterGrid({
    required this.book,
    required this.currentChapter,
    required this.onChapterSelected,
  });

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

    final primaryColor = isSepia ? AppTheme.sepiaText : AppTheme.primaryColor;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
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
            child: Text(
              book.kazakhName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isSepia ? AppTheme.sepiaText : null,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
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
                final isCurrent = chapterNum == currentChapter;

                return InkWell(
                  onTap: () => onChapterSelected(chapterNum),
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
                          color: isCurrent ? Colors.white : (isSepia ? AppTheme.sepiaText : null),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
