import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers & Models
import '../../providers/notes_provider.dart';
import '../../models/note_model.dart';

// Config & Widgets
import '../../config/constants.dart';
import 'note_card.dart'; // Imports NoteListTile

class NoteListView extends StatelessWidget {
  final List<Note> notes;
  
  const NoteListView({super.key, required this.notes});
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        
        return Dismissible(
          key: Key(note.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding, 
              vertical: 6
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error,
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: Icon(
              Icons.delete_sweep_rounded, 
              color: Theme.of(context).colorScheme.onError, 
              size: 28
            ),
          ),
          confirmDismiss: (direction) async {
            return await _showDeleteConfirmation(context, note);
          },
          onDismissed: (direction) {
            context.read<NotesProvider>().deleteNote(note.id);
          },
          // CRITICAL: We reuse the modular tile instead of rewriting the UI!
          child: NoteListTile(note: note), 
        );
      },
    );
  }
  
  Future<bool?> _showDeleteConfirmation(BuildContext context, Note note) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        title: Text(
          'Delete Note', 
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
        ),
        content: Text(
          'Delete "${note.title.isEmpty ? 'Untitled' : note.title}"?', 
          style: Theme.of(context).textTheme.bodyLarge
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              elevation: 0,
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}