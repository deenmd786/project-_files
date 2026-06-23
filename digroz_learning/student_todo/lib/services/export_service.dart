import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../config/constants.dart';

class ExportService {
  static Future<File> exportTasksAsPDF(List<Task> tasks) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              AppConstants.appName,
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#6C63FF'),
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Exported on ${DateFormat(AppConstants.dateTimeFormat).format(DateTime.now())}',
            style: pw.TextStyle(color: PdfColors.grey),
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.SizedBox(height: 20),
          ...tasks.map((task) => _buildTaskSection(task)),
        ],
      ),
    );
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/tasks_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
  
      static pw.Widget _buildTaskSection(Task task) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        // Fix: Changed 'cross:' back to 'crossAxisAlignment:'
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Container(
                width: 12,
                height: 12,
                decoration: pw.BoxDecoration(
                  color: task.isCompleted ? PdfColors.green : PdfColors.grey300,
                  shape: pw.BoxShape.circle,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: pw.Text(
                  task.title.isEmpty ? 'Untitled Task' : task.title,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    decoration: task.isCompleted ? pw.TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              _buildPriorityBadge(task.priority),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              task.description,
              style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
            ),
          ],
          if (task.dueDate != null) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'Due: ${DateFormat(AppConstants.dateFormat).format(task.dueDate!)}',
              style: pw.TextStyle(fontSize: 12, color: PdfColors.blue),
            ),
          ],
          if (task.subtasks.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text('Subtasks:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ...task.subtasks.map((sub) => pw.Row(
                  children: [
                    pw.Container(
                      width: 8,
                      height: 8,
                      decoration: pw.BoxDecoration(
                        color: sub.isCompleted ? PdfColors.green : PdfColors.grey300,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                    pw.SizedBox(width: 4),
                    pw.Text(sub.title, style: pw.TextStyle(fontSize: 11)),
                  ],
                )),
          ],
        ],
      ),
    );
  }


  
  static pw.Widget _buildPriorityBadge(String priority) {
    PdfColor color;
    switch (priority.toLowerCase()) {
      case 'high':
        color = PdfColor.fromHex('#FF6B6B');
        break;
      case 'medium':
        color = PdfColor.fromHex('#FFA726');
        break;
      default:
        color = PdfColor.fromHex('#66BB6A');
    }
    
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: pw.BoxDecoration(
        color: color,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Text(
        priority,
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
      ),
    );
  }
  
  static Future<File> exportTasksAsCSV(List<Task> tasks) async {
    final buffer = StringBuffer();
    buffer.writeln('Title,Description,Priority,Due Date,Status,Category,Tags');
    
    for (var task in tasks) {
      buffer.writeln(
        '"${task.title}","${task.description}","${task.priority}","${task.dueDate != null ? DateFormat(AppConstants.dateFormat).format(task.dueDate!) : ''}","${task.isCompleted ? 'Completed' : 'Pending'}","${task.categoryId}","${task.tags.join(';')}"',
      );
    }
    
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/tasks_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(buffer.toString());
    return file;
  }
  
  static Future<void> shareTasks(List<Task> tasks, String format) async {
    File file;
    switch (format.toUpperCase()) {
      case 'PDF':
        file = await exportTasksAsPDF(tasks);
        break;
      case 'CSV':
        file = await exportTasksAsCSV(tasks);
        break;
      default:
        file = await exportTasksAsPDF(tasks);
    }
    
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: '${AppConstants.appName} Export',
    );
  }
}