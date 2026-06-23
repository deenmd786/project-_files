import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Providers & Config
import '../providers/task_provider.dart';
import '../config/constants.dart';

// Widgets
import '../widgets/common/banner_ad_widget.dart';
import '../widgets/search/search_components.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  late Box _cacheBox;
  String _searchQuery = '';
  List<String> _recentSearches = [];
  bool _isFocused = false;
  
  @override
  void initState() {
    super.initState();
    _cacheBox = Hive.box(AppConstants.cacheBox);
    _loadRecentSearches();

    _focusNode.requestFocus();
    
    // UX UPGRADE: Track focus to animate the search bar
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }
  
  // DYNAMIC: Loads real data from local storage
  void _loadRecentSearches() {
    final savedSearches = _cacheBox.get('recent_searches', defaultValue: <dynamic>[]);
    setState(() {
      _recentSearches = List<String>.from(savedSearches);
    });
  }

  // DYNAMIC: Saves real data to local storage
  void _saveRecentSearch(String query) {
    if (query.trim().isEmpty) return;
    
    setState(() {
      // Remove if it exists to push it to the top
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      
      // Keep only the latest 10 searches
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }
    });
    
    _cacheBox.put('recent_searches', _recentSearches);
  }

  void _clearAllRecentSearches() {
    setState(() => _recentSearches.clear());
    _cacheBox.put('recent_searches', []);
  }

  void _removeRecentSearch(String query) {
    setState(() => _recentSearches.remove(query));
    _cacheBox.put('recent_searches', _recentSearches);
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
    context.read<TaskProvider>().setSearchQuery(value);
  }

  void _onSearchSubmitted(String value) {
    _saveRecentSearch(value);
  }

  void _applyQuickSearch(String query) {
    _searchController.text = query;
    _onSearchChanged(query);
    _saveRecentSearch(query);
    _focusNode.unfocus(); // Dismiss keyboard after tapping a suggestion
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    // Clear the search query in provider when leaving the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TaskProvider>().setSearchQuery('');
    });
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.08),
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SearchAppBar(
                controller: _searchController,
                focusNode: _focusNode,
                isFocused: _isFocused,
                searchQuery: _searchQuery,
                onChanged: _onSearchChanged,
                onSubmitted: _onSearchSubmitted,
                onClear: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
              ),
              Expanded(
                child: _searchQuery.isEmpty
                    ? SearchSuggestionsWidget(
                        recentSearches: _recentSearches,
                        onClearAll: _clearAllRecentSearches,
                        onRemoveSearch: _removeRecentSearch,
                        onSuggestionTap: _applyQuickSearch,
                      )
                    : const SearchResultsWidget(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomBannerAd(), // MONETIZATION ADDED
    );
  }
}