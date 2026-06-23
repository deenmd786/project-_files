import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../providers/notes_provider.dart';
import '../notes/note_card.dart';
import '../common/search_bar.dart';

// ==========================================
// HOME APP BAR
// ==========================================
class HomeAppBar extends StatelessWidget {
  final int noteCount;
  final String? selectedNotebookId;
  final List<dynamic> notebooks; // Change to Notebook model if available

  const HomeAppBar({
    super.key, 
    required this.noteCount, 
    this.selectedNotebookId, 
    required this.notebooks,
  });

  @override
  Widget build(BuildContext context) {
    String headerTitle = 'My Notes';
    if (selectedNotebookId != null) {
      final int index = notebooks.indexWhere((n) => n.id == selectedNotebookId);
      if (index != -1) headerTitle = notebooks[index].name;
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16), // Adjust padding using AppConstants
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded( 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headerTitle,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ).animate().fadeIn().slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  Text(
                    '$noteCount notes',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      fontWeight: FontWeight.w600,
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
                ],
              ),
            ),
            Row(
              children: [
                _buildActionBtn(context, Icons.search_rounded, '/search'),
                const SizedBox(width: 8),
                _buildActionBtn(context, Icons.library_books_rounded, '/notebooks'),
                const SizedBox(width: 8),
                _buildActionBtn(context, Icons.settings_rounded, '/settings'),
              ],
            ).animate().fadeIn().slideX(begin: 0.1),
          ],
        ),
      ),
    );
  }

  // UX UPGRADE: Glassy, premium icon buttons
  Widget _buildActionBtn(BuildContext context, IconData icon, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

// ==========================================
// QUICK STATS FILTER PILLS
// ==========================================
class QuickStatsFilter extends StatelessWidget {
  final String activeFilter;
  final Function(String) onFilterChanged;

  const QuickStatsFilter({super.key, required this.activeFilter, required this.onFilterChanged});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 50, 
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16), 
          children: [
            _buildStatPill(context, 'All', Icons.note_rounded, colorScheme.primary, 'all', 0),
            _buildStatPill(context, 'Pinned', Icons.push_pin_rounded, Colors.orange, 'pinned', 1),
            _buildStatPill(context, 'Favorites', Icons.star_rounded, Colors.amber, 'favorites', 2),
            _buildStatPill(context, 'Archive', Icons.archive_rounded, Colors.grey, 'archive', 3),
          ],
        ),
      ),
    );
  }

  // UX UPGRADE: Pill shapes with dynamic text contrast
 // UX UPGRADE: Pill shapes with dynamic text contrast
  Widget _buildStatPill(BuildContext context, String title, IconData icon, Color baseColor, String filterKey, int index) {
    final isSelected = activeFilter == filterKey;
    final colorScheme = Theme.of(context).colorScheme;
    
    final textColor = isSelected 
        ? (baseColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white) 
        : colorScheme.onSurface;

    return GestureDetector(
      onTap: () => onFilterChanged(filterKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20), 
        decoration: BoxDecoration(
          color: isSelected ? baseColor : colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            // BUG FIX: Correctly referencing Theme.of(context).dividerColor
            color: isSelected ? baseColor : Theme.of(context).dividerColor.withOpacity(0.1),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(color: baseColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))
          ] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? textColor : baseColor, size: 18),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
  }
}

// ==========================================
// SORT & FILTER BAR
// ==========================================
class SortAndFilterBar extends StatelessWidget {
  final String viewMode;
  final Function(String) onViewModeChanged;

  const SortAndFilterBar({super.key, required this.viewMode, required this.onViewModeChanged});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Row(
          children: [
            const Expanded(child: PremiumSearchBar()), // Ensure this exists in your project
            const SizedBox(width: 12),
            _buildViewToggle(context),
            const SizedBox(width: 12),
            _buildSortDropdown(context),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildToggleBtn(context, Icons.grid_view_rounded, 'grid'),
          _buildToggleBtn(context, Icons.view_list_rounded, 'list'),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(BuildContext context, IconData icon, String mode) {
    final isSelected = viewMode == mode;
    final theme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => onViewModeChanged(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? theme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected ? [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
          ] : null,
        ),
        child: Icon(icon, size: 20, color: isSelected ? theme.primary : theme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildSortDropdown(BuildContext context) {
    return PopupMenuButton<String>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).colorScheme.surface,
      onSelected: (value) => context.read<NotesProvider>().setSortOrder(value),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'updated', child: Text('Last Updated')),
        PopupMenuItem(value: 'created', child: Text('Date Created')),
        PopupMenuItem(value: 'title', child: Text('Title A-Z')),
      ],
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.sort_rounded, size: 22, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

// ==========================================
// GRID / LIST / EMPTY STATES
// ==========================================
class NotesListOrGrid extends StatelessWidget {
  final List<dynamic> notes; // Replace dynamic with Note model
  final String viewMode;
  final bool isCompact;

  const NotesListOrGrid({super.key, required this.notes, required this.viewMode, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    if (viewMode == 'grid') {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), // Safe area for FAB
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isCompact ? 3 : 2, 
            mainAxisSpacing: isCompact ? 10.0 : 16.0, 
            crossAxisSpacing: isCompact ? 10.0 : 16.0,
            childAspectRatio: isCompact ? 1.0 : 0.85, 
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => NoteCard(note: notes[index])
                .animate()
                .fadeIn(duration: 400.ms, delay: (40 * index).ms)
                .slideY(begin: 0.1),
            childCount: notes.length,
          ),
        ),
      );
    } else {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), // Safe area for FAB
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Container(
                height: 140, // <-- FIX: Add a fixed height so Expanded/Flexible widgets don't crash
                margin: const EdgeInsets.only(bottom: 12),
                child: NoteCard(note: notes[index]) 
              )
              .animate()
              .fadeIn(duration: 400.ms, delay: (40 * index).ms)
              .slideX(begin: 0.05),
            childCount: notes.length,
          ),
        ),
      );
    }
  }
}

class PinnedNotesSection extends StatelessWidget {
  final List<dynamic> pinnedNotes; // Replace dynamic with Note model

  const PinnedNotesSection({super.key, required this.pinnedNotes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Pinned', icon: Icons.push_pin_rounded),
        SizedBox(
          height: 180, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: pinnedNotes.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0), 
                child: SizedBox(
                  width: 160,
                  child: NoteCard(note: pinnedNotes[index]),
                ),
              ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;

  const SectionHeader({super.key, required this.title, this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyNotesState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyNotesState({
    super.key, 
    this.title = 'No notes yet', 
    this.subtitle = 'Tap + to create your first note', 
    this.icon = Icons.note_add_rounded
  });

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
            child: Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }
}