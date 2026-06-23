import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../models/note_model.dart';
import '../../config/constants.dart';
import 'note_card.dart';

class NoteGridView extends StatelessWidget {
  final List<Note> notes;
  final ScrollController? scrollController;
  
  const NoteGridView({
    super.key,
    required this.notes,
    this.scrollController,
  });
  
  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      controller: scrollController,
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        final height = _calculateCardHeight(note);
        
        return SizedBox(
          height: height,
          child: NoteCard(note: note),
        );
      },
    );
  }
  
  double _calculateCardHeight(Note note) {
    if (note.title.isEmpty && note.content.isEmpty) {
      return 120;
    }
    
    final contentLength = note.content.length;
    final titleLength = note.title.length;
    
    if (contentLength > 500) return 280;
    if (contentLength > 200) return 220;
    if (contentLength > 100) return 180;
    if (titleLength > 50) return 160;
    
    return 140;
  }
}