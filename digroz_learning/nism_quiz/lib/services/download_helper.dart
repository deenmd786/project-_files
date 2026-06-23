import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class DownloadHelper {

  // 1. Check if a specific file exists (for the UI icon)
  Future<bool> isFileDownloaded(String seriesId, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$seriesId/$fileName');
    return await file.exists();
  }

  // 2. Get the full local path (to open the file)
  Future<String> getLocalPath(String seriesId, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$seriesId/$fileName';
  }

  // 3. ONLY fetch the Menu/Index (Super fast)
  Future<void> fetchSeriesIndex(
      String seriesId,
      String baseUrl,
      String indexFilename,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final seriesDir = Directory('${directory.path}/$seriesId');

    if (!await seriesDir.exists()) {
      await seriesDir.create(recursive: true);
    }

    // Fix: Ensure we don't end up with double slashes if baseUrl has a trailing slash
    final cleanBaseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final String indexUrl = "$cleanBaseUrl/$indexFilename";
    final indexFile = File('${seriesDir.path}/index.json');

    print("🔗 Fetching Index Menu: $indexUrl");

    // Always fetch the latest index so the user gets new chapters
    await _downloadFile(indexUrl, indexFile, isCritical: true);
  }

  // 4. Updated Download Logic to handle Absolute URLs
  Future<bool> downloadSingleFile(String seriesBaseUrl, String seriesId, dynamic bookletOrFileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      
      // Determine the URL and the filename
      String finalUrl;
      String fileName;

      if (bookletOrFileName is String) {
        // Old way: just a filename
        fileName = bookletOrFileName;
        final cleanBaseUrl = seriesBaseUrl.endsWith('/') ? seriesBaseUrl.substring(0, seriesBaseUrl.length - 1) : seriesBaseUrl;
        finalUrl = "$cleanBaseUrl/$fileName";
      } else {
        // New way: pass the whole Booklet object
        fileName = bookletOrFileName.url.split('/').last; // Get "booklet_1.pdf"
        finalUrl = bookletOrFileName.url; // Use the specific URL from the booklet data
      }

      final targetFile = File('${directory.path}/$seriesId/$fileName');
      
      if (!await targetFile.parent.exists()) {
        await targetFile.parent.create(recursive: true);
      }

      print("🔗 Downloading File: $finalUrl");
      await _downloadFile(finalUrl, targetFile);
      return true;
    } catch (e) {
      print("❌ Error downloading: $e");
      return false;
    }
  }

  // Internal Helper
  Future<void> _downloadFile(String url, File targetFile, {bool isCritical = false}) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;

        // 🛡️ VALIDATION: Only check PDF headers if the target file is actually supposed to be a PDF
        if (targetFile.path.toLowerCase().endsWith('.pdf')) {
          // Valid PDFs must start with '%PDF' (0x25 0x50 0x44 0x46)
          if (bytes.length < 4 || 
              bytes[0] != 0x25 || bytes[1] != 0x50 || bytes[2] != 0x44 || bytes[3] != 0x46) {
            throw Exception("Downloaded file is not a valid PDF (might be HTML error page). URL: $url");
          }
        }

        await targetFile.writeAsBytes(bytes);
      } else {
        throw Exception("Server Error: ${response.statusCode} for URL: $url");
      }
    } catch (e) {
      if (await targetFile.exists()) await targetFile.delete();
      if (isCritical) rethrow;
      throw Exception("Download failed: $e");
    }
  }
}