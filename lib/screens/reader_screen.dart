import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../providers/bible_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/bookmarks_provider.dart';
import '../providers/notes_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/verse_widget.dart';
import '../widgets/chapter_selector.dart';
import '../widgets/reading_settings_sheet.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  Set<int> _selectedVerses = {};
  bool _isSelectionMode = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleVerseSelection(int verseNumber) {
    setState(() {
      if (_selectedVerses.contains(verseNumber)) {
        _selectedVerses.remove(verseNumber);
        if (_selectedVerses.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedVerses.add(verseNumber);
        _isSelectionMode = true;
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedVerses.clear();
      _isSelectionMode = false;
    });
  }

  String _getSelectedText(BibleProvider bible) {
    final chapter = bible.currentChapterData;
    if (chapter == null) return '';

    final book = bible.currentBook;
    final sortedVerses = _selectedVerses.toList()..sort();
    
    final verses = sortedVerses.map((num) {
      try {
        return chapter.verses.firstWhere((v) => v.number == num);
      } catch (_) {
        return null;
      }
    }).whereType<Verse>();

    final text = verses.map((v) => '${v.number}. ${v.text}').join('\n');
    final reference = '${book?.kazakhName ?? ''} ${bible.currentChapter}:${sortedVerses.first}'
        '${sortedVerses.length > 1 ? '-${sortedVerses.last}' : ''}';

    return '$text\n\n— $reference';
  }

  void _shareSelectedVerses(BibleProvider bible) {
    final text = _getSelectedText(bible);
    Share.share(text);
    _clearSelection();
  }

  void _copySelectedVerses(BibleProvider bible) {
    final text = _getSelectedText(bible);
    Clipboard.setData(ClipboardData(text: text));
    _clearSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Көшірілді'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _bookmarkSelectedVerses(BibleProvider bible, BookmarksProvider bookmarks) {
    final sortedVerses = _selectedVerses.toList()..sort();
    for (final verseNum in sortedVerses) {
      final ref = VerseReference(
        bookId: bible.currentBookId,
        chapter: bible.currentChapter,
        verse: verseNum,
      );
      if (!bookmarks.isBookmarked(ref)) {
        bookmarks.addBookmark(ref);
      }
    }
    _clearSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${sortedVerses.length} аят бетбелгіленді'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _highlightSelectedVerses(BibleProvider bible, NotesProvider notes, HighlightColor color) {
    final sortedVerses = _selectedVerses.toList()..sort();
    for (final verseNum in sortedVerses) {
      final ref = VerseReference(
        bookId: bible.currentBookId,
        chapter: bible.currentChapter,
        verse: verseNum,
      );
      notes.setHighlight(ref, color);
    }
    _clearSelection();
  }

  void _showHighlightColorPicker(BibleProvider bible, NotesProvider notes) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Түсті таңдаңыз',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: HighlightColor.values.map((color) {
                return InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    _highlightSelectedVerses(bible, notes, color);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color.color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        color.kazakhName.substring(0, 1),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showChapterSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ChapterSelector(),
    );
  }

  void _showReadingSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ReadingSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
    final settings = context.watch<SettingsProvider>();
    final bookmarks = context.watch<BookmarksProvider>();
    final notes = context.watch<NotesProvider>();

    final book = bible.currentBook;
    final chapter = bible.currentChapterData;
    final isSepia = settings.isSepia;
    final isAmoled = settings.isAmoled;

    // Get background color based on theme
    Color backgroundColor;
    if (isSepia) {
      backgroundColor = AppTheme.sepiaBackground;
    } else if (isAmoled) {
      backgroundColor = AppTheme.amoledBackground;
    } else {
      backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: isSepia 
            ? AppTheme.sepiaSurface 
            : isAmoled 
                ? AppTheme.amoledSurface 
                : null,
        title: GestureDetector(
          onTap: _showChapterSelector,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  book?.kazakhName ?? 'Киелі Жазу',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isSepia ? AppTheme.sepiaText : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${bible.currentChapter}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSepia ? AppTheme.sepiaText : null,
                ),
              ),
              Icon(
                Icons.arrow_drop_down,
                color: isSepia ? AppTheme.sepiaText : null,
              ),
            ],
          ),
        ),
        actions: [
          if (_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () => _copySelectedVerses(bible),
              tooltip: 'Көшіру',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _shareSelectedVerses(bible),
              tooltip: 'Бөлісу',
            ),
            IconButton(
              icon: const Icon(Icons.bookmark_add),
              onPressed: () => _bookmarkSelectedVerses(bible, bookmarks),
              tooltip: 'Бетбелгілеу',
            ),
            IconButton(
              icon: const Icon(Icons.format_color_fill),
              onPressed: () => _showHighlightColorPicker(bible, notes),
              tooltip: 'Бояу',
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _clearSelection,
              tooltip: 'Болдырмау',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.text_fields),
              onPressed: _showReadingSettings,
              tooltip: 'Баптау',
            ),
          ],
        ],
      ),
      body: bible.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chapter == null || chapter.verses.isEmpty
              ? _buildEmptyState()
              : _buildVersesList(bible, settings, notes, chapter),
      bottomNavigationBar: _isSelectionMode
          ? null
          : _buildNavigationBar(bible, isSepia, isAmoled),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book,
            size: 64,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Бұл тарауда мәлімет жоқ',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _showChapterSelector,
            child: const Text('Басқа тарауды таңдау'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersesList(
    BibleProvider bible,
    SettingsProvider settings,
    NotesProvider notes,
    Chapter chapter,
  ) {
    final highlights = notes.getHighlightsForChapter(
      bible.currentBookId,
      bible.currentChapter,
    );
    final verseNotes = notes.getNotesForChapter(
      bible.currentBookId,
      bible.currentChapter,
    );

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: chapter.verses.length,
      itemBuilder: (context, index) {
        final verse = chapter.verses[index];
        final isSelected = _selectedVerses.contains(verse.number);
        final highlight = highlights[verse.number];
        final note = verseNotes[verse.number];

        return VerseWidget(
          verse: verse,
          isSelected: isSelected,
          highlight: highlight,
          hasNote: note != null,
          showVerseNumbers: settings.showVerseNumbers,
          fontSize: 18 * settings.fontScale,
          lineHeight: settings.lineSpacing,
          isSepia: settings.isSepia,
          isAmoled: settings.isAmoled,
          onTap: () => _toggleVerseSelection(verse.number),
          onLongPress: () {
            if (!_isSelectionMode) {
              _toggleVerseSelection(verse.number);
            }
          },
        );
      },
    );
  }

  Widget _buildNavigationBar(BibleProvider bible, bool isSepia, bool isAmoled) {
    Color bgColor;
    Color fgColor;
    
    if (isSepia) {
      bgColor = AppTheme.sepiaSurface;
      fgColor = AppTheme.sepiaText;
    } else if (isAmoled) {
      bgColor = AppTheme.amoledSurface;
      fgColor = AppTheme.primaryLight;
    } else {
      bgColor = Theme.of(context).cardColor;
      fgColor = Theme.of(context).iconTheme.color ?? AppTheme.primaryColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Previous chapter button
            TextButton.icon(
              onPressed: bible.canGoPrevious
                  ? () => bible.previousChapter()
                  : null,
              icon: Icon(Icons.chevron_left, color: bible.canGoPrevious ? fgColor : Colors.grey),
              label: Text(
                'Алдыңғы',
                style: TextStyle(
                  color: bible.canGoPrevious ? fgColor : Colors.grey,
                ),
              ),
            ),

            // Chapter info
            GestureDetector(
              onTap: _showChapterSelector,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: fgColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${bible.currentChapter} тарау',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ),
            ),

            // Next chapter button
            TextButton.icon(
              onPressed: bible.canGoNext
                  ? () => bible.nextChapter()
                  : null,
              icon: Text(
                'Келесі',
                style: TextStyle(
                  color: bible.canGoNext ? fgColor : Colors.grey,
                ),
              ),
              label: Icon(Icons.chevron_right, color: bible.canGoNext ? fgColor : Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
