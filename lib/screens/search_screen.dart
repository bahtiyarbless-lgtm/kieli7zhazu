import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data_models.dart';
import '../providers/bible_provider.dart';
import '../providers/settings_provider.dart';
import '../themes/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _searchHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    final bible = context.read<BibleProvider>();
    final history = await bible.getSearchHistory();
    setState(() {
      _searchHistory = history;
    });
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;
    
    final bible = context.read<BibleProvider>();
    bible.search(query.trim());
    _loadSearchHistory();
  }

  void _goToResult(SearchResult result, BibleProvider bible) {
    bible.goToReference(result.reference);
    // Navigate to reader tab (index 0)
    // This would need a callback to parent or use a navigator
  }

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
    final settings = context.watch<SettingsProvider>();
    final isSepia = settings.isSepia;

    return Scaffold(
      backgroundColor: isSepia ? AppTheme.sepiaBackground : null,
      appBar: AppBar(
        backgroundColor: isSepia ? AppTheme.sepiaSurface : null,
        title: Text(
          'Іздеу',
          style: TextStyle(
            color: isSepia ? AppTheme.sepiaText : null,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onSubmitted: _performSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Іздеу...',
                prefixIcon: Icon(
                  Icons.search,
                  color: isSepia ? AppTheme.sepiaSecondary : null,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: isSepia ? AppTheme.sepiaSecondary : null,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          bible.clearSearch();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: isSepia 
                    ? AppTheme.sepiaSurface 
                    : Theme.of(context).inputDecorationTheme.fillColor,
              ),
              onChanged: (value) {
                setState(() {}); // Update clear button visibility
              },
            ),
          ),

          // Content
          Expanded(
            child: _buildContent(bible, isSepia),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BibleProvider bible, bool isSepia) {
    // If searching
    if (bible.isSearching) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // If has search results
    if (bible.searchQuery.isNotEmpty && bible.searchResults.isNotEmpty) {
      return _buildSearchResults(bible, isSepia);
    }

    // If searched but no results
    if (bible.searchQuery.isNotEmpty && bible.searchResults.isEmpty) {
      return _buildNoResults(bible.searchQuery, isSepia);
    }

    // Show search history and suggestions
    return _buildSearchSuggestions(bible, isSepia);
  }

  Widget _buildSearchResults(BibleProvider bible, bool isSepia) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '${bible.searchResults.length} нәтиже табылды',
            style: TextStyle(
              fontSize: 14,
              color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
            ),
          ),
        ),
        
        // Results list
        Expanded(
          child: ListView.builder(
            itemCount: bible.searchResults.length,
            itemBuilder: (context, index) {
              final result = bible.searchResults[index];
              return _SearchResultItem(
                result: result,
                query: bible.searchQuery,
                isSepia: isSepia,
                onTap: () => _goToResult(result, bible),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoResults(String query, bool isSepia) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '"$query" бойынша ештеңе табылмады',
            style: TextStyle(
              fontSize: 16,
              color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Басқа сөздерді қолданып көріңіз',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestions(BibleProvider bible, bool isSepia) {
    // Common search terms
    final suggestions = [
      'Құдай',
      'Иешуа',
      'сүйіспеншілік',
      'рахым',
      'иман',
      'дұға',
      'жаратылыс',
      'кешірім',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search history
          if (_searchHistory.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Соңғы іздеулер',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSepia ? AppTheme.sepiaText : null,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await bible.clearSearchHistory();
                    _loadSearchHistory();
                  },
                  child: Text(
                    'Тазалау',
                    style: TextStyle(
                      color: isSepia ? AppTheme.sepiaSecondary : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _searchHistory.map((query) {
                return ActionChip(
                  avatar: Icon(
                    Icons.history,
                    size: 18,
                    color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
                  ),
                  label: Text(query),
                  onPressed: () {
                    _searchController.text = query;
                    _performSearch(query);
                  },
                  backgroundColor: isSepia 
                      ? AppTheme.sepiaSurface 
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Suggestions
          Text(
            'Ұсынылатын іздеулер',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isSepia ? AppTheme.sepiaText : null,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              return ActionChip(
                label: Text(suggestion),
                onPressed: () {
                  _searchController.text = suggestion;
                  _performSearch(suggestion);
                },
                backgroundColor: isSepia 
                    ? AppTheme.sepiaSurface 
                    : null,
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Search tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Іздеу кеңестері',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '• Бір сөзбен немесе бірнеше сөзбен іздеңіз\n'
                  '• Қазақша сөздердің түбірін қолданыңыз\n'
                  '• Нақты аттарды іздеңіз: Иешуа, Мұса, Даут',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: isSepia ? AppTheme.sepiaText : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultItem extends StatelessWidget {
  final SearchResult result;
  final String query;
  final bool isSepia;
  final VoidCallback onTap;

  const _SearchResultItem({
    required this.result,
    required this.query,
    required this.isSepia,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        result.formattedReference,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: _buildHighlightedText(result.verseText, query),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isSepia ? AppTheme.sepiaSecondary : Colors.grey,
      ),
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    final queryLower = query.toLowerCase();
    final textLower = text.toLowerCase();
    final index = textLower.indexOf(queryLower);

    if (index == -1) {
      return Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isSepia ? AppTheme.sepiaSecondary : null,
        ),
      );
    }

    // Show text around the match
    final start = (index - 30).clamp(0, text.length);
    final end = (index + query.length + 50).clamp(0, text.length);
    
    final before = text.substring(start, index);
    final match = text.substring(index, index + query.length);
    final after = text.substring(index + query.length, end);

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(
          color: isSepia ? AppTheme.sepiaSecondary : Colors.black87,
          fontSize: 14,
        ),
        children: [
          if (start > 0) const TextSpan(text: '...'),
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: TextStyle(
              backgroundColor: Colors.yellow.withOpacity(0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: after),
          if (end < text.length) const TextSpan(text: '...'),
        ],
      ),
    );
  }
}
