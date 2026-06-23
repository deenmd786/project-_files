import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class DownloadHelper {

  // 1. Check if the series folder exists
  Future<bool> isSeriesDownloaded(String seriesId) async {
    final directory = await getApplicationDocumentsDirectory();
    final indexFile = File('${directory.path}/$seriesId/index.json');
    return await indexFile.exists();
  }

  // 2. Main logic to download Index + All Chapters
  Future<void> downloadSeriesData(
      String seriesId,
      String baseUrl,
      String indexFilename,
      Function(String status, double progress) onProgress
  ) async {

    final directory = await getApplicationDocumentsDirectory();
    final seriesDir = Directory('${directory.path}/$seriesId');

    if (!await seriesDir.exists()) {
      await seriesDir.create(recursive: true);
    }

    // 🔹 STEP A: Download Index (CRITICAL)
    onProgress("Fetching Menu...", 0.05);

    final String indexUrl = "$baseUrl/$indexFilename";
    final indexFile = File('${seriesDir.path}/index.json');

    await _downloadFile(indexUrl, indexFile, isCritical: true);

    // 🔹 STEP B: Read Index
    final String indexContent = await indexFile.readAsString();
    final List<dynamic> chapters = json.decode(indexContent);

    // 🔹 STEP C: Count total files
    int totalFiles = 0;
    for (var c in chapters) {
      if (c['quiz_file'] != null) totalFiles++;
      if (c['note_file'] != null) totalFiles++;
      if (c['test_file'] != null) totalFiles++;
    }

    if (totalFiles == 0) totalFiles = 1;

    int downloadedCount = 0;

    // 🔹 STEP D: Download Files
    for (var chapter in chapters) {

      await _handleFile(chapter['quiz_file'], baseUrl, seriesDir);
      downloadedCount++;
      onProgress("Downloading ${chapter['name']} Quiz...",
          downloadedCount / totalFiles);

      await _handleFile(chapter['note_file'], baseUrl, seriesDir);
      downloadedCount++;
      onProgress("Downloading ${chapter['name']} Notes...",
          downloadedCount / totalFiles);

      await _handleFile(chapter['test_file'], baseUrl, seriesDir);
      downloadedCount++;
      onProgress("Downloading ${chapter['name']} Test Paper...",
          downloadedCount / totalFiles);
    }

    onProgress("Completed!", 1.0);
  }

  // 🔹 Maintain folder structure automatically
  Future<void> _handleFile(
      String? remotePath,
      String baseUrl,
      Directory seriesDir
      ) async {

    if (remotePath == null) return;

    // Maintain original folder structure
    File localFile = File('${seriesDir.path}/$remotePath');

    // Create subfolder if needed
    await localFile.parent.create(recursive: true);

    // Skip if already exists
    if (!await localFile.exists()) {
      await _downloadFile("$baseUrl/$remotePath", localFile);
    }
  }

  // 🔹 File download helper
  Future<void> _downloadFile(
      String url,
      File targetFile,
      {bool isCritical = false}
      ) async {

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        await targetFile.writeAsBytes(response.bodyBytes);
      } else {
        print("File not found: $url");
        if (isCritical) throw Exception("Critical file missing: $url");
      }
    } catch (e) {
      print("Download error: $e");
      if (isCritical) rethrow;
    }
  }
}
