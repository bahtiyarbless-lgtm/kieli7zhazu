import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../providers/bible_provider.dart';
import '../providers/bookmarks_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/reading_history_provider.dart';
import '../themes/app_theme.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;

    return Scaffold(
      backgroundColor: isSepia ? AppTheme.sepiaBackground : null,
      appBar: AppBar(
        backgroundColor: isSepia ? AppTheme.sepiaSurface : null,
        title: Text(
          'Бетбелгілер',
          style: TextStyle(
            color: isSepia ? AppTheme.sepiaText : null,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Бетбелгілер'),
            Tab(text: 'Бояулар'),
            Tab(text: 'Жазбалар'),
            Tab(text: 'Тарих'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BookmarksTab(isSepia: isSepia),
          _HighlightsTab(isSepia: isSepia),
          _NotesTab(isSepia: isSepia),
          _HistoryTab(isSepia: isSepia),
        ],
      ),
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  final bool isSepia;

  const _BookmarksTab({required this.isSepia});

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<BookmarksProvider>();
    final bible = context.watch<BibleProvider>();

    if (bookmarks.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookmarks.bookmarks.isEmpty) {
      return _buildEmptyState(
        icon: Icons.bookmark_outline,
        message: 'Бетбелгілер жоқ',
        hint: 'Аяттарды ұзақ басып бетбелгілеуге болады',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: bookmarks.bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = bookmarks.bookmarks[index];
        final book = bible.getBookById(bookmark.reference.bookId);
        final verse = bible.getVerse(bookmark.reference);

        return Dismissible(
          key: Key(bookmark.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            bookmarks.removeBookmark(bookmark.id);
          },
          child: ListTile(
            onTap: () {
              bible.goToReference(bookmark.reference);
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.bookmark,
                color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
              ),
            ),
            title: Text(
              '${book?.kazakhName ?? ''} ${bookmark.reference.chapter}:${bookmark.reference.verse}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSepia ? AppTheme.sepiaText : null,
              ),
            ),
            subtitle: verse != null
                ? Text(
                    verse.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSepia ? AppTheme.sepiaSecondary : null,
                    ),
                  )
                : null,
            trailing: Text(
              _formatDate(bookmark.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Бүгін';
    if (diff.inDays == 1) return 'Кеше';
    if (diff.inDays < 7) return '${diff.inDays} күн бұрын';
    return '${date.day}.${date.month}.${date.year}';
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String hint,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: isSepia ? AppTheme.sepiaText : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _HighlightsTab extends StatelessWidget {
  final bool isSepia;

  const _HighlightsTab({required this.isSepia});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>();
    final bible = context.watch<BibleProvider>();

    if (notes.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (notes.highlights.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.format_color_fill,
              size: 64,
              color: Colors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Боялған аяттар жоқ',
              style: TextStyle(
                fontSize: 16,
                color: isSepia ? AppTheme.sepiaText : Colors.grey[700],
              ),
            ),
          ],
        ),
      );
    }

    // Group by color
    final byColor = <HighlightColor, List<Highlight>>{};
    for (final highlight in notes.highlights) {
      byColor.putIfAbsent(highlight.color, () => []).add(highlight);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: byColor.entries.map((entry) {
        return ExpansionTile(
          leading: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: entry.key.color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          title: Text(
            '${entry.key.kazakhName} (${entry.value.length})',
            style: TextStyle(
              color: isSepia ? AppTheme.sepiaText : null,
            ),
          ),
          children: entry.value.map((highlight) {
            final book = bible.getBookById(highlight.reference.bookId);
            final verse = bible.getVerse(highlight.reference);

            return ListTile(
              onTap: () {
                bible.goToReference(highlight.reference);
              },
              title: Text(
                '${book?.kazakhName ?? ''} ${highlight.reference.chapter}:${highlight.reference.verse}',
                style: TextStyle(
                  color: isSepia ? AppTheme.sepiaText : null,
                ),
              ),
              subtitle: verse != null
                  ? Text(
                      verse.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSepia ? AppTheme.sepiaSecondary : null,
                      ),
                    )
                  : null,
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

class _NotesTab extends StatelessWidget {
  final bool isSepia;

  const _NotesTab({required this.isSepia});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>();
    final bible = context.watch<BibleProvider>();

    if (notes.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (notes.notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_outlined,
              size: 64,
              color: Colors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Жазбалар жоқ',
              style: TextStyle(
                fontSize: 16,
                color: isSepia ? AppTheme.sepiaText : Colors.grey[700],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: notes.notes.length,
      itemBuilder: (context, index) {
        final note = notes.notes[index];
        final book = bible.getBookById(note.reference.bookId);

        return ListTile(
          onTap: () {
            bible.goToReference(note.reference);
          },
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.note,
              color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
            ),
          ),
          title: Text(
            '${book?.kazakhName ?? ''} ${note.reference.chapter}:${note.reference.verse}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSepia ? AppTheme.sepiaText : null,
            ),
          ),
          subtitle: Text(
            note.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSepia ? AppTheme.sepiaSecondary : null,
            ),
          ),
        );
      },
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final bool isSepia;

  const _HistoryTab({required this.isSepia});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<ReadingHistoryProvider>();
    final bible = context.watch<BibleProvider>();

    if (history.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final recentLocations = history.recentLocations;

    if (recentLocations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Оқу тарихы жоқ',
              style: TextStyle(
                fontSize: 16,
                color: isSepia ? AppTheme.sepiaText : Colors.grey[700],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Clear history button
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Соңғы оқылған орындар',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSepia ? AppTheme.sepiaText : null,
                ),
              ),
              TextButton(
                onPressed: () => history.clearHistory(),
                child: const Text('Тазалау'),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            itemCount: recentLocations.length,
            itemBuilder: (context, index) {
              final entry = recentLocations[index];
              final book = bible.getBookById(entry.reference.bookId);

              return ListTile(
                onTap: () {
                  bible.goToReference(entry.reference);
                },
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.history,
                    color: Colors.grey,
                  ),
                ),
                title: Text(
                  '${book?.kazakhName ?? ''} ${entry.reference.chapter}',
                  style: TextStyle(
                    color: isSepia ? AppTheme.sepiaText : null,
                  ),
                ),
                subtitle: Text(
                  _formatTimestamp(entry.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) return 'Қазір';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин бұрын';
    if (diff.inHours < 24) return '${diff.inHours} сағ бұрын';
    if (diff.inDays == 1) return 'Кеше';
    return '${diff.inDays} күн бұрын';
  }
}
