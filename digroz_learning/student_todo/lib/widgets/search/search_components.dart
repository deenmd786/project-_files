import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/constants.dart';
import '../../providers/task_provider.dart';
import '../tasks/task_card.dart';

// ==========================================
// ANIMATED SEARCH APP BAR
// ==========================================
class SearchAppBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final String searchQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const SearchAppBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isFocused,
    required this.searchQuery,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 24, AppConstants.defaultPadding, 16),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              height: 52,
              decoration: BoxDecoration(
                color: isFocused ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isFocused ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor.withOpacity(0.05),
                  width: 1.5,
                ),
                boxShadow: isFocused ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(isDark ? 0.2 : 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ] : [],
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textAlignVertical: TextAlignVertical.center, 
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search tasks by title...',
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isFocused ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: onClear,
                          icon: Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn().slideX(begin: -0.05),
    );
  }
}

// ==========================================
// SUGGESTIONS & RECENT SEARCHES
// ==========================================
class SearchSuggestionsWidget extends StatelessWidget {
  final List<String> recentSearches;
  final VoidCallback onClearAll;
  final Function(String) onRemoveSearch;
  final Function(String) onSuggestionTap;

  const SearchSuggestionsWidget({
    super.key,
    required this.recentSearches,
    required this.onClearAll,
    required this.onRemoveSearch,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      physics: const BouncingScrollPhysics(),
      children: [
        if (recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: onClearAll,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ).animate().fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 8),
          
          ...recentSearches.asMap().entries.map((entry) {
            final index = entry.key;
            final search = entry.value;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.history_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              title: Text(search, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
              trailing: IconButton(
                icon: Icon(Icons.close_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onPressed: () => onRemoveSearch(search),
              ),
              onTap: () => onSuggestionTap(search),
            ).animate().fadeIn(delay: (30 * index).ms).slideX(begin: 0.05);
          }),
        ],
        
        const SizedBox(height: 32),
        Text(
          'Quick Filters',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ).animate().fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildFilterChip(context, 'Overdue', 0),
            _buildFilterChip(context, 'High Priority', 1),
            _buildFilterChip(context, 'Due Today', 2),
            _buildFilterChip(context, 'Completed', 3),
            _buildFilterChip(context, 'Pinned', 4),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, int index) {
    return FilterChip(
      label: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
      selected: false,
      onSelected: (value) => onSuggestionTap(label.toLowerCase()),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    ).animate().fadeIn(delay: (40 * index).ms).scale(begin: const Offset(0.9, 0.9));
  }
}

// ==========================================
// SEARCH RESULTS (DYNAMIC)
// ==========================================
class SearchResultsWidget extends StatelessWidget {
  const SearchResultsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        if (provider.tasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        blurRadius: 40,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 44,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                  ),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                 .scaleXY(end: 1.05, duration: 2.seconds, curve: Curves.easeInOut),
                 
                const SizedBox(height: 24),
                Text(
                  'No results found',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                const SizedBox(height: 8),
                Text(
                  'Try different keywords or check spelling',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 8),
          physics: const BouncingScrollPhysics(),
          itemCount: provider.tasks.length,
          itemBuilder: (context, index) {
            return TaskCardWidget(task: provider.tasks[index])
                .animate()
                .fadeIn(duration: AppConstants.normalAnim, delay: (40 * index).ms)
                .slideX(begin: 0.05); 
          },
        );
      },
    );
  }
}