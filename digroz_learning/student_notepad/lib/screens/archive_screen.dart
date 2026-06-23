import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';

// Widgets
import '../widgets/notes/note_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/banner_ad_widget.dart';

// Config
import '../config/constants.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  @override
  Widget build(BuildContext context) {
    // Read the compact view preference to keep the grid consistent with Home
    final isCompact = context.watch<ThemeProvider>().useCompactView;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        // UX UPGRADE: Premium fade gradient matching Home/Editor/Settings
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
              _buildHeader().animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
              
              Expanded(
                child: Consumer<NotesProvider>(
                  builder: (context, provider, child) {
                    final archivedNotes = provider.archivedNotes;
                    
                    if (archivedNotes.isEmpty) {
                      return const EmptyState(
                        icon: Icons.archive_outlined,
                        title: 'Archive is Empty',
                        subtitle: 'Notes you archive will safely rest here.',
                      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9));
                    }
                    
                    return GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isCompact ? 3 : 2,
                        childAspectRatio: isCompact ? 1.0 : 0.85,
                        crossAxisSpacing: isCompact ? 10.0 : 16.0,
                        mainAxisSpacing: isCompact ? 10.0 : 16.0,
                      ),
                      itemCount: archivedNotes.length,
                      itemBuilder: (context, index) {
                        final note = archivedNotes[index];
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: NoteCard(note: note),
                            ),
                            
                            // UX UPGRADE: Glassy unarchive overlay button
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surface.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: IconButton(
                                  iconSize: 20,
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Unarchive Note',
                                  onPressed: () {
                                    provider.toggleArchive(note.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Restored "${note.title}"'),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        action: SnackBarAction(
                                          label: 'UNDO',
                                          textColor: Theme.of(context).colorScheme.primary,
                                          onPressed: () => provider.toggleArchive(note.id),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.unarchive_rounded,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ).animate()
                         .fadeIn(duration: 400.ms, delay: (40 * index).ms)
                         .slideY(begin: 0.1);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomBannerAd(), // Ensure consistency with ads
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 16, AppConstants.defaultPadding, 8),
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
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Archive',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          
          Consumer<NotesProvider>(
            builder: (context, provider, child) {
              if (provider.archivedNotes.isNotEmpty) {
                // UX UPGRADE: Premium soft-error button styling
                return InkWell(
                  onTap: () => _showEmptyArchiveDialog(provider),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_sweep_rounded, size: 18, color: Theme.of(context).colorScheme.error),
                        const SizedBox(width: 6),
                        Text(
                          'Empty',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }

  void _showEmptyArchiveDialog(NotesProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        title: Text(
          'Empty Archive', 
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
        ),
        content: Text(
          'Are you sure you want to permanently delete all archived notes? This cannot be undone.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () {
              for (var note in provider.archivedNotes) {
                provider.deleteNote(note.id);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete All', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}