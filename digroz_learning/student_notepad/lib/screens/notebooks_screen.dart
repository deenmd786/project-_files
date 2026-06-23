import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers
import '../providers/notebooks_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart'; // <-- Added to support compact view

// Widgets
import '../widgets/notebooks/notebook_card.dart';
import '../widgets/notebooks/notebook_dialog.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/banner_ad_widget.dart';

// Config
import '../config/constants.dart';

class NotebooksScreen extends StatelessWidget {
  const NotebooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read the compact view preference to keep the grid consistent
    final isCompact = context.watch<ThemeProvider>().useCompactView;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        // UX UPGRADE: Premium fade gradient matching other screens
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
              const NotebooksAppBar().animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
              
              Expanded(
                child: Consumer<NotebooksProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    }
                    
                    if (provider.notebooks.isEmpty) {
                      return EmptyState(
                        icon: Icons.library_books_outlined,
                        title: 'No Notebooks Yet',
                        subtitle: 'Create notebooks to organize your notes by topic',
                        onAction: () => _showCreateDialog(context),
                        actionLabel: 'Create Notebook',
                      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9));
                    }
                    
                    // Pass isCompact to the grid content
                    return NotebooksGridContent(isCompact: isCompact);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 4,
        onPressed: () => _showCreateDialog(context),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Notebook', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      ).animate().fadeIn(delay: 400.ms).slideY(begin: 1.0),
      
      bottomNavigationBar: const BottomBannerAd(),
    );
  }

  void _showCreateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const NotebookDialog(),
    );
  }
}

// ============================================================================
// MODULAR SUB-WIDGETS
// ============================================================================

class NotebooksAppBar extends StatelessWidget {
  const NotebooksAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.defaultPadding, 
        16, 
        AppConstants.defaultPadding, 
        16
      ),
      child: Row(
        children: [
          // UX UPGRADE: Glassy back button
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded, 
                size: 20, 
                color: Theme.of(context).colorScheme.primary
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Notebooks',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          // UX UPGRADE: Glassy sort button
          InkWell(
            onTap: () => _showSortOptions(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.sort_rounded, 
                size: 22, 
                color: Theme.of(context).colorScheme.primary
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sort By',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.access_time_rounded),
                title: const Text('Date Created'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha_rounded),
                title: const Text('Name'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.note_rounded),
                title: const Text('Number of Notes'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class NotebooksGridContent extends StatelessWidget {
  final bool isCompact; // Added to support responsive grid layouts

  const NotebooksGridContent({
    super.key,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    // HIGH-PERFORMANCE REFINEMENT: Selector shields the parent grid structure 
    // from deep updates, rebuilding exclusively when the actual list changes.
    return Selector<NotebooksProvider, List<dynamic>>(
      selector: (_, provider) => provider.notebooks,
      builder: (context, notebooks, child) {
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 8, AppConstants.defaultPadding, 100), // Bottom padding for FAB
          // UX UPGRADE: Grid dynamically adjusts based on user settings
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isCompact ? 3 : 2,
            childAspectRatio: isCompact ? 1.0 : 0.85,
            crossAxisSpacing: isCompact ? 10.0 : 16.0,
            mainAxisSpacing: isCompact ? 10.0 : 16.0,
          ),
          itemCount: notebooks.length,
          itemBuilder: (context, index) {
            final notebook = notebooks[index];
            return NotebookCard(
              notebook: notebook,
              onTap: () {
                context.read<NotesProvider>().setSelectedNotebook(notebook.id);
                Navigator.pop(context);
              },
              onEdit: () => _showEditDialog(context, notebook),
              onDelete: () => _showDeleteDialog(context, notebook),
            ).animate()
              .fadeIn(duration: 400.ms, delay: (40 * index).ms)
              .slideY(begin: 0.1);
          },
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, dynamic notebook) {
    showDialog(
      context: context,
      builder: (context) => NotebookDialog(notebook: notebook),
    );
  }

  void _showDeleteDialog(BuildContext context, dynamic notebook) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          'Delete Notebook', 
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
        ),
        content: Text('Are you sure you want to delete "${notebook.name}"? All nested categorizations will be cleared.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<NotebooksProvider>().deleteNotebook(notebook.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}