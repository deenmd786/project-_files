import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers & Models
import '../providers/search_provider.dart';
import '../providers/notes_provider.dart'; 
import '../providers/theme_provider.dart'; 
import '../models/note_model.dart';

// Widgets
import '../widgets/notes/note_card.dart';
import '../widgets/common/banner_ad_widget.dart'; // Persistent monetization component

// Config
import '../config/constants.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final activeNotebookId = context.watch<NotesProvider>().selectedNotebookId;
    final isContextual = activeNotebookId != null;
    final isCompact = context.watch<ThemeProvider>().useCompactView;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        // UX UPGRADE: Premium fade gradient matching Home, Archive, and Notebooks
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
              // MODULAR COMPONENT 1: High-performance input area
              SearchAppBar(
                controller: _searchController,
                focusNode: _focusNode,
                isContextual: isContextual,
                onChanged: (value) {
                  setState(() {}); // Updates the local visibility state of the clear button
                  context.read<SearchProvider>().performSearch(value);
                },
                onBackTap: () {
                  context.read<SearchProvider>().clearSearch();
                  Navigator.pop(context);
                },
                onClearTap: () {
                  _searchController.clear();
                  setState(() {});
                  context.read<SearchProvider>().clearSearch();
                },
              ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
              
              // MODULAR COMPONENT 2: Content router based on runtime states
              Expanded(
                child: Consumer<SearchProvider>(
                  builder: (context, provider, child) {
                    List<Note> displayResults = provider.searchResults;
                    if (isContextual) {
                      displayResults = displayResults
                          .where((note) => note.notebookId == activeNotebookId)
                          .toList();
                    }

                    if (provider.isSearching) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    }
                    
                    if (provider.searchQuery.isEmpty && provider.activeFilter.isEmpty) {
                      return SearchSuggestions(
                        provider: provider,
                        onSuggestionTap: (search) {
                          _searchController.text = search;
                          setState(() {});
                          provider.performSearch(search);
                        },
                      ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.05);
                    }
                    
                    if (displayResults.isEmpty) {
                      return NoSearchResultsState(isContextual: isContextual)
                          .animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9));
                    }
                    
                    return SearchResultsGrid(
                      results: displayResults,
                      isCompact: isCompact,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // Clean display anchor for active ads matching layout structure
      bottomNavigationBar: const BottomBannerAd(),
    );
  }
}

// ============================================================================
// MODULAR SUB-WIDGETS
// ============================================================================

class SearchAppBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isContextual;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackTap;
  final VoidCallback onClearTap;

  const SearchAppBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isContextual,
    required this.onChanged,
    required this.onBackTap,
    required this.onClearTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 16, AppConstants.defaultPadding, 16),
      child: Row(
        children: [
          // UX UPGRADE: Glassy back button matching global styling
          InkWell(
            onTap: onBackTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Container(
              height: 50, // Slightly taller for a more premium input feel
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.08)), // Subtle edge
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textAlignVertical: TextAlignVertical.center, 
                onChanged: onChanged,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  isDense: true, 
                  hintText: isContextual 
                      ? 'Search in this notebook...' 
                      : 'Search notes, content, tags...',
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 22,
                  ),
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          onPressed: onClearTap,
                          icon: const Icon(Icons.clear_rounded, size: 20),
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding), 
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SearchSuggestions extends StatelessWidget {
  final SearchProvider provider;
  final ValueChanged<String> onSuggestionTap;

  const SearchSuggestions({
    super.key,
    required this.provider,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      children: [
        if (provider.recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: () => provider.clearRecentSearches(),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...provider.recentSearches.asMap().entries.map((entry) {
            int index = entry.key;
            String search = entry.value;
            return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.history_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(search, style: Theme.of(context).textTheme.bodyLarge),
                trailing: IconButton(
                  icon: Icon(Icons.close_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  onPressed: () => provider.removeRecentSearch(search),
                ),
                onTap: () => onSuggestionTap(search),
              ).animate().fadeIn(delay: (40 * index).ms).slideX(begin: -0.05);
          }),
          const SizedBox(height: 24),
        ],
        Text(
          'Quick Filters',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: [
            _buildFilterChip(context, 'Pinned', 0),
            _buildFilterChip(context, 'Favorites', 1),
            _buildFilterChip(context, 'Last 7 days', 2),
            _buildFilterChip(context, 'Last 30 days', 3),
            _buildFilterChip(context, 'With attachments', 4),
          ],
        ),
      ],
    );
  }

 Widget _buildFilterChip(BuildContext context, String label, int index) {
    final filterKey = label.toLowerCase();
    final isSelected = provider.activeFilter == filterKey;
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context); // <-- Added Theme reference
    
    return FilterChip(
      label: Text(
        label, 
        style: theme.textTheme.bodyMedium?.copyWith(
          color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        ),
      ),
      selected: isSelected,
      onSelected: (value) {
        FocusScope.of(context).unfocus();
        provider.toggleFilter(filterKey);
      },
      backgroundColor: colorScheme.surfaceVariant.withOpacity(0.5),
      selectedColor: colorScheme.primary,
      checkmarkColor: colorScheme.onPrimary,
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          // FIX: Changed colorScheme.dividerColor to theme.dividerColor
          color: isSelected ? colorScheme.primary : theme.dividerColor.withOpacity(0.1),
          width: 1.5,
        ),
      ),
    ).animate().fadeIn(delay: (200 + (50 * index)).ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class SearchResultsGrid extends StatelessWidget {
  final List<Note> results;
  final bool isCompact;

  const SearchResultsGrid({
    super.key,
    required this.results,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isCompact ? 3 : 2, 
        mainAxisSpacing: isCompact ? 10.0 : 16.0,
        crossAxisSpacing: isCompact ? 10.0 : 16.0,
        childAspectRatio: isCompact ? 1.0 : 0.85, 
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        return NoteCard(note: results[index])
            .animate()
            .fadeIn(duration: 400.ms, delay: (40 * index).ms)
            .slideY(begin: 0.1); 
      },
    );
  }
}

class NoSearchResultsState extends StatelessWidget {
  final bool isContextual;

  const NoSearchResultsState({super.key, required this.isContextual});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isContextual ? 'No results in this notebook' : 'No matches found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your keywords or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}