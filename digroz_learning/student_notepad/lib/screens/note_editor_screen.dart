import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers & Models
import '../providers/notes_provider.dart';
import '../models/note_model.dart';

// Widgets & Utils
import '../widgets/notes/rich_text_editor.dart';
import '../config/constants.dart';

class NoteEditorScreen extends StatefulWidget {
  final String? noteId;
  
  const NoteEditorScreen({super.key, this.noteId});
  
  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  Note? _note; 
  bool _isNewNote = true;
  final TextEditingController _titleController = TextEditingController();
  
  Timer? _debounceTimer;
  
  @override
  void initState() {
    super.initState();
    _loadNote();
  }
  
  Future<void> _loadNote() async {
    await Future.delayed(Duration.zero);
    if (!mounted) return;

    if (widget.noteId != null) {
      final provider = context.read<NotesProvider>();
      try {
        final note = provider.allNotes.firstWhere(
          (n) => n.id == widget.noteId,
        );
        setState(() {
          _note = note;
          _isNewNote = false;
          _titleController.text = note.title;
        });
      } catch (e) {
        setState(() {
          _note = Note(id: DateTime.now().millisecondsSinceEpoch.toString());
          _isNewNote = true;
        });
      }
    } else {
      setState(() {
        _note = Note(id: DateTime.now().millisecondsSinceEpoch.toString());
        _isNewNote = true;
      });
    }
  }
  
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _titleController.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _autoSave();
    });
  }

  Future<bool> _autoSave() async {
    if (_note == null) return false;
    
    final isTitleEmpty = _note!.title.trim().isEmpty;
    final isContentEmpty = _note!.content.trim().isEmpty || 
                           _note!.content.trim() == '[{"insert":"\\n"}]';

    final provider = context.read<NotesProvider>();

    // 1. If it's completely empty, handle deletion/abortion
    if (isTitleEmpty && isContentEmpty) {
      if (!_isNewNote) {
        provider.deleteNote(_note!.id);
      }
      return false; // <-- Return false because it was empty/deleted
    }
    
    // 2. Normal Save Logic
    if (_isNewNote) {
      _isNewNote = false; 
      
      try {
        final typedTitle = _note!.title;
        final typedContent = _note!.content;
        final typedColor = _note!.color;
        
        final newNote = await provider.createNote();
        
        if (mounted) {
          _note = newNote; 
          _note!.title = typedTitle;
          _note!.content = typedContent;
          _note!.color = typedColor;
          await provider.updateNote(_note!);
        }
        return true; // <-- Return true on successful creation
      } catch (e) {
        _isNewNote = true; 
        return false; // <-- Return false if creation failed
      }
    } else {
      await provider.updateNote(_note!);
      return true; // <-- Return true on successful update
    }
  }

  // UX UPGRADE: Manual save triggered by the Floating Action Button
  void _manualSave() {
    _debounceTimer?.cancel();
    // Hide keyboard
    FocusScope.of(context).unfocus();
    
    _autoSave().then((wasSaved) {
      if (mounted) {
        if (wasSaved) {
          // Note was successfully saved
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text('Note saved successfully', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 2),
            ),
          );
          
          // Go back to the home screen ONLY when the note is saved
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        } else {
          // Optional: Show a message that empty notes aren't saved
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Cannot save an empty note.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }
  
  void _saveAndExit() {
    _debounceTimer?.cancel(); 
    _autoSave().then((_) {
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  void _handleMenuAction(String action, Note currentNote) {
    final provider = context.read<NotesProvider>();
    
    switch (action) {
      case 'favorite':
        setState(() => currentNote.isFavorite = !currentNote.isFavorite);
        _autoSave();
        break;
      case 'pin':
        if (_isNewNote) {
          _autoSave().then((_) => provider.togglePin(currentNote.id));
        } else {
          provider.togglePin(currentNote.id);
        }
        break;
      case 'archive':
        if (_isNewNote) {
          _autoSave().then((_) => provider.toggleArchive(currentNote.id));
        } else {
          provider.toggleArchive(currentNote.id);
        }
        break;
      case 'duplicate':
        if (!_isNewNote) provider.duplicateNote(currentNote.id); 
        break;
      case 'export':
        // Implement export
        break;
      case 'delete':
        _showDeleteDialog(currentNote.id);
        break;
    }
  }

  void _showDeleteDialog(String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('Delete Note', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this note?', style: Theme.of(context).textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () {
              if (!_isNewNote) {
                context.read<NotesProvider>().deleteNote(id);
              }
              Navigator.pop(dialogContext); // Close dialog
              Navigator.pop(context); // Close editor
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
  
  @override
  Widget build(BuildContext context) {
    if (_note == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Center(
          child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
        ),
      );
    }
    
    final currentNote = _note!;
    
    return PopScope(
      canPop: false, // Prevent default back navigation
      onPopInvoked: (didPop) {
        if (didPop) return;
        _saveAndExit(); // Intercept hardware back button to save first
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Container(
          // UX UPGRADE: Premium fade gradient matching Home/To-Do lists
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
                // MODULAR COMPONENT 1: The App Bar
                EditorAppBar(
                  note: currentNote,
                  titleController: _titleController,
                  onTitleChanged: (value) {
                    currentNote.title = value;
                    _onInputChanged();
                  },
                  onBackTap: _saveAndExit,
                  onMenuAction: (action) => _handleMenuAction(action, currentNote),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
                
                // MODULAR COMPONENT 2: The Editor Body
                Expanded(
                  child: EditorContent(
                    note: currentNote,
                    onContentChanged: (content) {
                      currentNote.content = content;
                      _onInputChanged(); 
                    },
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.05),
                ),
              ],
            ),
          ),
        ),
        
        // UX UPGRADE: Animated Save FAB
        floatingActionButton: FloatingActionButton.extended(
          elevation: 4,
          onPressed: _manualSave,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          icon: const Icon(Icons.save_rounded),
          label: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 1.0),
      ),
    );
  }
}

// ============================================================================
// MODULAR SUB-WIDGETS
// ============================================================================

class EditorAppBar extends StatelessWidget {
  final Note note;
  final TextEditingController titleController;
  final Function(String) onTitleChanged;
  final VoidCallback onBackTap;
  final Function(String) onMenuAction;

  const EditorAppBar({
    super.key,
    required this.note,
    required this.titleController,
    required this.onTitleChanged,
    required this.onBackTap,
    required this.onMenuAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          // UX UPGRADE: Glassy back button matching HomeScreen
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
            child: TextField(
              controller: titleController,
              onChanged: onTitleChanged,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Note title...',
                hintStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  fontWeight: FontWeight.bold,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // UX UPGRADE: Glassy wrapper around popup menu
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded, 
                color: Theme.of(context).colorScheme.primary,
                size: 22,
              ), 
              tooltip: 'Note Options',
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Theme.of(context).colorScheme.surface,
              elevation: 4,
              offset: const Offset(0, 45), // Pushes menu just below the button
              onSelected: onMenuAction,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'favorite', 
                  child: Row(
                    children: [
                      Icon(
                        note.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: note.isFavorite ? Colors.amber : Theme.of(context).colorScheme.onSurface,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(note.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'pin', 
                  child: Row(
                    children: [
                      Icon(Icons.push_pin_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Pin Note'),
                    ],
                  )
                ),
                const PopupMenuItem(
                  value: 'archive', 
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Archive'),
                    ],
                  )
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'delete', 
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error, size: 20),
                      const SizedBox(width: 12),
                      Text('Delete Note', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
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

class EditorContent extends StatelessWidget {
  final Note note;
  final Function(String) onContentChanged;

  const EditorContent({
    super.key,
    required this.note,
    required this.onContentChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppConstants.defaultPadding, 
        0, 
        AppConstants.defaultPadding, 
        AppConstants.defaultPadding
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        // Clean, modern shadow that grounds the editor
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.08),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: RichTextEditor(
          content: note.content,
          onChanged: onContentChanged,
        ),
      ),
    );
  }
}