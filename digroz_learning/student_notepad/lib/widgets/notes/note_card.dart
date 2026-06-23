import 'dart:convert'; // Added for JSON decoding
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// Providers
import '../../providers/notes_provider.dart';

// Models & Formatting
import '../../models/note_model.dart';
import '../../utils/date_formatter.dart'; 
import '../../utils/text_formatter.dart';

// Config
import '../../config/constants.dart';

// ==========================================
// HELPER: PARSE RICH TEXT JSON TO PLAIN TEXT
// ==========================================
String _parseDeltaToPlainText(String content) {
  try {
    // Check if the content is a Delta JSON array
    if (content.trim().startsWith('[')) {
      final List<dynamic> delta = jsonDecode(content);
      StringBuffer buffer = StringBuffer();
      
      for (var op in delta) {
        if (op.containsKey('insert') && op['insert'] is String) {
          buffer.write(op['insert']);
        }
      }
      return buffer.toString().trim();
    }
  } catch (e) {
    // If decoding fails, fall back to original content
  }
  return content;
}

// ==========================================
// NOTE CARD (GRID VIEW)
// ==========================================
class NoteCard extends StatelessWidget {
  final Note note;
  
  const NoteCard({super.key, required this.note});
  
  void _showDeleteDialog(BuildContext context, Note note) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        // UX UPGRADE: Hardcoded premium colors matching home screen
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        surfaceTintColor: Colors.transparent, // Prevents Flutter's default material tint
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        title: Text(
          'Delete Note', 
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          )
        ),
        content: Text(
          'Are you sure you want to delete "${note.title.isEmpty ? 'Untitled' : note.title}"?',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<NotesProvider>().deleteNote(note.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent, // Hardcoded error color for consistency
              foregroundColor: Colors.white,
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
    // FIX: Parse the JSON Delta to actual text BEFORE applying formatting
    final rawText = _parseDeltaToPlainText(note.content);
    final cleanPreview = TextFormatter.extractExcerpt(TextFormatter.stripHtml(rawText), maxWords: 15);
    final readTime = TextFormatter.readingTime(rawText);
    final displayTime = DateFormatter.formatRelative(note.updatedAt); 
    
    // Adaptive color logic for light/dark mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWhiteNote = note.color == Colors.white || note.color.value == 0xFFFFFFFF;
    
    // Dynamic background respecting theme and note color
    final cardColor = isWhiteNote 
        ? (isDark ? const Color(0xFF2C2C2C) : Colors.white)
        : note.color.withOpacity(isDark ? 0.2 : 0.6);

    final borderColor = isWhiteNote
        ? Theme.of(context).dividerColor.withOpacity(0.1)
        : note.color.withOpacity(isDark ? 0.4 : 0.8);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/note-editor', arguments: note.id),
      onLongPress: () {
        HapticFeedback.mediumImpact(); 
        _showDeleteDialog(context, note);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(isDark ? 0.1 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isVeryCompact = constraints.maxHeight < 100;
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Prevents overflow in grids
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        maxLines: isVeryCompact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (note.isPinned) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.push_pin_rounded, 
                        size: 16, 
                        color: Theme.of(context).colorScheme.primary
                      ),
                    ]
                  ],
                ),
                
                const SizedBox(height: 8),
                Text(
                  cleanPreview.isEmpty ? 'No additional text...' : cleanPreview,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                  maxLines: isVeryCompact ? 2 : 4,
                  overflow: TextOverflow.ellipsis,
                ),
                
                if (!isVeryCompact) ...[
                  const Spacer(), // Replaces Flexible to push footer to bottom safely
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.schedule_rounded, size: 12, color: Theme.of(context).colorScheme.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      readTime,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (note.tags.isNotEmpty)
                                ...note.tags.take(2).map((tag) => Container(
                                      margin: const EdgeInsets.only(right: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        tag,
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        displayTime,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          }
        ),
      ),
    );
  }
}

// ==========================================
// NOTE LIST TILE (LIST VIEW)
// ==========================================
class NoteListTile extends StatelessWidget {
  final Note note;
  
  const NoteListTile({super.key, required this.note});
  
  void _showDeleteDialog(BuildContext context, Note note) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        // UX UPGRADE: Hardcoded premium colors matching home screen
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        title: Text(
          'Delete Note', 
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          )
        ),
        content: Text(
          'Are you sure you want to delete "${note.title.isEmpty ? 'Untitled' : note.title}"?',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<NotesProvider>().deleteNote(note.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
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
    // FIX: Parse the JSON Delta to actual text
    final rawText = _parseDeltaToPlainText(note.content);
    final cleanPreview = TextFormatter.extractExcerpt(TextFormatter.stripHtml(rawText), maxWords: 10);
    final displayTime = DateFormatter.formatRelative(note.updatedAt);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWhiteNote = note.color == Colors.white || note.color.value == 0xFFFFFFFF;
    
    // Dynamic background respecting theme and note color
    final cardColor = isWhiteNote 
        ? (isDark ? const Color(0xFF2C2C2C) : Colors.white)
        : note.color.withOpacity(isDark ? 0.2 : 0.6);

    final borderColor = isWhiteNote
        ? Theme.of(context).dividerColor.withOpacity(0.1)
        : note.color.withOpacity(isDark ? 0.4 : 0.8);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/note-editor', arguments: note.id),
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showDeleteDialog(context, note);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(isDark ? 0.1 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cleanPreview.isEmpty ? 'No text content' : cleanPreview,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  displayTime,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (note.isPinned)
                  Icon(Icons.push_pin_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}