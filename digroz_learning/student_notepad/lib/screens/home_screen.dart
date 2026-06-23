import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers
import '../providers/theme_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/notebooks_provider.dart';

// Widgets
import '../widgets/common/banner_ad_widget.dart';
import '../widgets/home/home_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _viewMode = 'grid';
  String _activeFilter = 'all'; 

  @override
  Widget build(BuildContext context) {
    final isCompact = context.watch<ThemeProvider>().useCompactView;  

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          // UX UPGRADE: Premium fade gradient matching the To-Do List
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
          child: Consumer2<NotesProvider, NotebooksProvider>(
            builder: (context, notesProvider, notebooksProvider, child) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  HomeAppBar(
                    noteCount: notesProvider.noteCount,
                    selectedNotebookId: notesProvider.selectedNotebookId,
                    notebooks: notebooksProvider.notebooks,
                  ),
                  
                  QuickStatsFilter(
                    activeFilter: _activeFilter,
                    onFilterChanged: (filter) => setState(() => _activeFilter = filter),
                  ),
                  
                  SortAndFilterBar(
                    viewMode: _viewMode,
                    onViewModeChanged: (mode) => setState(() => _viewMode = mode),
                  ),
                  
                  ..._buildNotesContent(notesProvider, isCompact), 
                ],
              );
            },
          ),
        ),
      ),
      
      floatingActionButton: FloatingActionButton.extended(
        elevation: 4,
        onPressed: () => Navigator.pushNamed(context, '/note-editor', arguments: null),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      ).animate().fadeIn(delay: 400.ms).slideY(begin: 1.0),
      
      bottomNavigationBar: const BottomBannerAd(),
    );
  }

  // --- Logic for determining what notes to show ---
  List<Widget> _buildNotesContent(NotesProvider provider, bool isCompact) {
    if (provider.isLoading) {
      return [SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary)))];
    }
    
    if (_activeFilter != 'all') {
      return _buildFilteredNotes(provider, isCompact);
    }

    if (provider.notes.isEmpty) {
      return [const SliverFillRemaining(hasScrollBody: false, child: EmptyNotesState())];
    }

    List<Widget> slivers = [];
    if (provider.pinnedNotes.isNotEmpty) {
      slivers.add(SliverToBoxAdapter(child: PinnedNotesSection(pinnedNotes: provider.pinnedNotes)));
      slivers.add(const SliverToBoxAdapter(child: SectionHeader(title: 'Recent Notes')));
    }

    if (provider.unpinnedNotes.isNotEmpty) {
      slivers.add(NotesListOrGrid(notes: provider.unpinnedNotes, viewMode: _viewMode, isCompact: isCompact));
    }

    return slivers;
  }

  List<Widget> _buildFilteredNotes(NotesProvider provider, bool isCompact) {
    List<dynamic> filteredNotes = []; // Replace 'dynamic' with 'Note' model
    String emptyMessage = 'No notes found';
    IconData emptyIcon = Icons.search_off_rounded;

    if (_activeFilter == 'pinned') {
      filteredNotes = provider.pinnedNotes;
      emptyMessage = 'No pinned notes';
      emptyIcon = Icons.push_pin_outlined;
    } else if (_activeFilter == 'favorites') {
      filteredNotes = provider.allNotes.where((note) => note.isFavorite).toList();
      emptyMessage = 'No favorite notes yet';
      emptyIcon = Icons.star_border_rounded;
    } else if (_activeFilter == 'archive') {
      filteredNotes = provider.allNotes.where((note) => note.isArchived).toList();
      emptyMessage = 'Archive is empty';
      emptyIcon = Icons.archive_outlined;
    }

    if (filteredNotes.isEmpty) {
      return [SliverFillRemaining(hasScrollBody: false, child: EmptyNotesState(title: emptyMessage, icon: emptyIcon))];
    }
    return [NotesListOrGrid(notes: filteredNotes, viewMode: _viewMode, isCompact: isCompact)];
  }
}