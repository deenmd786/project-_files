import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/notebooks_provider.dart';
import '../../models/notebook_model.dart';

class FolderTree extends StatelessWidget {
  final Function(Notebook)? onNotebookSelected;
  final String? selectedNotebookId;
  
  const FolderTree({
    super.key,
    this.onNotebookSelected,
    this.selectedNotebookId,
  });
  
  @override
  Widget build(BuildContext context) {
    return Consumer<NotebooksProvider>(
      builder: (context, provider, child) {
        if (provider.notebooks.isEmpty) {
          return Center(
            child: Text(
              'No notebooks yet',
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          );
        }
        
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.notebooks.length,
          itemBuilder: (context, index) {
            final notebook = provider.notebooks[index];
            final isSelected = notebook.id == selectedNotebookId;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? notebook.color.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: notebook.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    notebook.icon,
                    color: notebook.color,
                    size: 20,
                  ),
                ),
                title: Text(
                  notebook.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? notebook.color
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  '${notebook.noteCount} notes',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_rounded, color: notebook.color)
                    : null,
                onTap: () => onNotebookSelected?.call(notebook),
              ),
            );
          },
        );
      },
    );
  }
}