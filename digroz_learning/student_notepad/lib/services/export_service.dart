import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/note_model.dart';

class ExportService {
  static Future<File> exportNoteAsPDF(Note note) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              note.title.isEmpty ? 'Untitled Note' : note.title,
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Created: ${_formatDate(note.createdAt)}',
            style: pw.TextStyle(color: PdfColors.grey),
          ),
          pw.Text(
            'Last Modified: ${_formatDate(note.updatedAt)}',
            style: pw.TextStyle(color: PdfColors.grey),
          ),
          if (note.tags.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              'Tags: ${note.tags.join(', ')}',
              style: pw.TextStyle(color: PdfColors.blue),
            ),
          ],
          pw.SizedBox(height: 30),
          pw.Divider(),
          pw.SizedBox(height: 20),
          pw.Text(
            note.content,
            style: const pw.TextStyle(
              fontSize: 12,
              lineSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/${note.title}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
  
  static Future<File> exportNoteAsMarkdown(Note note) async {
    final markdown = '''
# ${note.title.isEmpty ? 'Untitled Note' : note.title}

**Created:** ${_formatDate(note.createdAt)}  
**Last Modified:** ${_formatDate(note.updatedAt)}  
**Tags:** ${note.tags.join(', ')}

---

${note.content}
''';
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/${note.title}_${DateTime.now().millisecondsSinceEpoch}.md');
    await file.writeAsString(markdown);
    return file;
  }
  
  static Future<File> exportNoteAsHTML(Note note) async {
    final html = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${note.title.isEmpty ? 'Untitled Note' : note.title}</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; line-height: 1.6; }
        .header { border-bottom: 2px solid #6C63FF; padding-bottom: 20px; margin-bottom: 30px; }
        .title { color: #6C63FF; font-size: 28px; }
        .meta { color: #666; font-size: 14px; }
        .tags { color: #00BCD4; }
        .content { margin-top: 30px; white-space: pre-wrap; }
    </style>
</head>
<body>
    <div class="header">
        <h1 class="title">${note.title.isEmpty ? 'Untitled Note' : note.title}</h1>
        <p class="meta">Created: ${_formatDate(note.createdAt)} | Last Modified: ${_formatDate(note.updatedAt)}</p>
        <p class="tags">Tags: ${note.tags.join(', ')}</p>
    </div>
    <div class="content">${note.content}</div>
</body>
</html>
''';
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/${note.title}_${DateTime.now().millisecondsSinceEpoch}.html');
    await file.writeAsString(html);
    return file;
  }
  
  static Future<void> shareNote(Note note, String format) async {
    File file;
    switch (format.toUpperCase()) {
      case 'PDF':
        file = await exportNoteAsPDF(note);
        break;
      case 'HTML':
        file = await exportNoteAsHTML(note);
        break;
      case 'MARKDOWN':
        file = await exportNoteAsMarkdown(note);
        break;
      default:
        file = await exportNoteAsPDF(note);
    }
    
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: note.title,
    );
  }
  
  static Future<List<Note>> exportMultipleNotes(List<Note> notes) async {
    final pdf = pw.Document();
    
    for (var note in notes) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                note.title.isEmpty ? 'Untitled Note' : note.title,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(note.content),
            ],
          ),
        ),
      );
    }
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/notes_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    await Share.shareXFiles([XFile(file.path)]);
    return notes;
  }
  
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}