import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../models/series_model.dart';

// ==========================================
// WORKBOOK SCREEN (WITH DOWNLOADER)
// ==========================================
class WorkbookScreen extends StatefulWidget {
  final SeriesModel series;

  const WorkbookScreen({Key? key, required this.series}) : super(key: key);

  @override
  State<WorkbookScreen> createState() => _WorkbookScreenState();
}

class _WorkbookScreenState extends State<WorkbookScreen> {
  final Map<int, double> _downloadProgress = {};
  final Map<int, int> _downloadTime = {};
  final Map<int, Timer?> _timers = {};
  final Map<int, bool> _isDownloading = {};
  final Map<int, String> _localFilePaths = {}; 

  @override
  void initState() {
    super.initState();
    _checkExistingDownloads();
  }

  // Generate a 100% safe file name (removes spaces, dashes, and special characters)
  String _getSafeFilename(String id, String title) {
    String cleanTitle = title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    return "${id}_$cleanTitle.pdf";
  }

  Future<void> _checkExistingDownloads() async {
    final dir = await getApplicationDocumentsDirectory();
    for (int i = 0; i < widget.series.booklets.length; i++) {
      final booklet = widget.series.booklets[i];
      final safeTitle = _getSafeFilename(widget.series.id, booklet.title);
      final file = File('${dir.path}/$safeTitle');
      
      if (await file.exists()) {
        setState(() {
          _localFilePaths[i] = file.path;
          _downloadProgress[i] = 1.0; 
        });
      }
    }
  }

  Future<void> _startRealDownload(int index, Booklet booklet) async {
    if (_isDownloading[index] == true) return; 

    setState(() {
      _isDownloading[index] = true;
      _downloadProgress[index] = 0.0;
      _downloadTime[index] = 0;
    });

    _timers[index]?.cancel();
    _timers[index] = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _downloadTime[index] = (_downloadTime[index] ?? 0) + 1;
      });
    });

    try {
      // Automatically clean the GitHub URL (Converts /refs/heads/main/ to /main/)
      String cleanUrl = booklet.url.replaceAll("/refs/heads/main/", "/main/");
      print("🌐 App is attempting to download from: $cleanUrl");

      final request = http.Request('GET', Uri.parse(cleanUrl));
      final response = await http.Client().send(request);

      if (response.statusCode != 200) {
        print("❌ Server rejected download. Status code: ${response.statusCode}");
        _timers[index]?.cancel();
        setState(() => _isDownloading[index] = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Server Error: ${response.statusCode}", style: const TextStyle(fontWeight: FontWeight.bold)), 
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
        return; 
      }
      
      final contentLength = response.contentLength;
      List<int> bytes = [];
      
      response.stream.listen(
        (List<int> newBytes) {
          bytes.addAll(newBytes);
          if (contentLength != null) {
            setState(() {
              _downloadProgress[index] = bytes.length / contentLength;
            });
          }
        },
        onDone: () async {
          _timers[index]?.cancel();

          // Check exactly what we downloaded
          if (bytes.length < 5) {
            setState(() => _isDownloading[index] = false);
            return;
          }

          // Magic Byte Check: Read the first 10 characters to ensure it's a PDF
          String fileHeader = String.fromCharCodes(bytes.take(10));
          if (!fileHeader.contains('%PDF')) {
            setState(() {
              _isDownloading[index] = false;
              _downloadProgress[index] = 0.0;
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Error: File is corrupted.", style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  duration: const Duration(seconds: 4),
                ),
              );
            }
            return; 
          }
          
          // Save the file if it passes the PDF check
          final dir = await getApplicationDocumentsDirectory();
          final safeTitle = _getSafeFilename(widget.series.id, booklet.title);
          final file = File('${dir.path}/$safeTitle');
          await file.writeAsBytes(bytes);

          setState(() {
            _isDownloading[index] = false;
            _downloadProgress[index] = 1.0;
            _localFilePaths[index] = file.path;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Text("Download Complete!", style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                backgroundColor: Colors.green.shade600,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
            _openPdfViewer(file.path, booklet.title);
          }
        },
        onError: (e) {
          _timers[index]?.cancel();
          setState(() {
            _isDownloading[index] = false;
            _downloadProgress[index] = 0.0;
          });
        },
        cancelOnError: true,
      );
    } catch (e) {
      _timers[index]?.cancel();
      setState(() => _isDownloading[index] = false);
    }
  }

  void _openPdfViewer(String path, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InAppPdfViewerScreen(filePath: path, title: title),
      ),
    );
  }

  @override
  void dispose() {
    for (var timer in _timers.values) {
      timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium light slate background
      appBar: AppBar(
        title: const Text(
          "Workbook",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.3),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade200, height: 1.0),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Premium Hero Banner ---
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE11D48), Color(0xFFF43F5E), Color(0xFFFB7185)], // Rose/Ruby gradient
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE11D48).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Icon(Icons.menu_book_rounded, size: 100, color: Colors.white.withOpacity(0.1)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "STUDY MATERIAL",
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.series.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              "Available PDFs",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: -0.5),
            ),
          ),

          // --- Workbook List ---
          Expanded(
            child: widget.series.booklets.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_off_rounded, size: 60, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text("No workbooks available.", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: widget.series.booklets.length,
                  itemBuilder: (context, index) {
                    final booklet = widget.series.booklets[index];
                    bool isDownloaded = _localFilePaths[index] != null;
                    bool isDownloading = _isDownloading[index] ?? false;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: _buildWorkbookTile(index, booklet, isDownloaded, isDownloading),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  // --- PREMIUM TILE WIDGET ---
  Widget _buildWorkbookTile(int index, Booklet booklet, bool isDownloaded, bool isDownloading) {
    Color activeColor = isDownloaded ? Colors.green.shade600 : const Color(0xFFE11D48);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeColor.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: activeColor.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: activeColor.withOpacity(0.1),
          highlightColor: activeColor.withOpacity(0.05),
          onTap: () {
            if (isDownloaded) {
              _openPdfViewer(_localFilePaths[index]!, booklet.title);
            } else {
              _startRealDownload(index, booklet);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 1. Icon Header
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDownloaded ? Icons.menu_book_rounded : Icons.picture_as_pdf_rounded, 
                    color: activeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // 2. Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booklet.title, 
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: -0.3,
                          color: Colors.black87,
                        )
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isDownloaded ? "Ready to Read" : "Tap to Download", 
                        style: TextStyle(
                          fontSize: 13, 
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        )
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),

                // 3. Trailing Action Icon/Spinner
                _buildTrailingAction(index, isDownloading, isDownloaded, activeColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailingAction(int index, bool isDownloading, bool isDownloaded, Color activeColor) {
    double? progress = _downloadProgress[index];

    if (isDownloading) {
      return SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: (progress != null && progress > 0) ? progress : null,
              strokeWidth: 3,
              backgroundColor: Colors.grey.shade100,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE11D48)),
            ),
            Text(
              "${_downloadTime[index] ?? 0}s",
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFE11D48)),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: activeColor.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(
        isDownloaded ? Icons.arrow_forward_ios_rounded : Icons.cloud_download_outlined, 
        size: isDownloaded ? 14 : 20, 
        color: activeColor
      ),
    );
  }
}

// ==========================================
// IN-APP PDF VIEWER SCREEN
// ==========================================
class InAppPdfViewerScreen extends StatefulWidget {
  final String filePath;
  final String title;

  const InAppPdfViewerScreen({Key? key, required this.filePath, required this.title}) : super(key: key);

  @override
  State<InAppPdfViewerScreen> createState() => _InAppPdfViewerScreenState();
}

class _InAppPdfViewerScreenState extends State<InAppPdfViewerScreen> {
  int _totalPages = 0;
  int _currentPage = 0;
  bool _isReady = false;
  String _errorMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.title, 
          style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade200, height: 1.0),
        ),
        actions: [
          if (_isReady)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100, 
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300)
                  ),
                  child: Text(
                    "Page ${_currentPage + 1} of $_totalPages", 
                    style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700, fontSize: 12)
                  ),
                ),
              ),
            )
        ],
      ),
      body: Stack(
        children: [
          PDFView(
            filePath: widget.filePath,
            enableSwipe: true,
            swipeHorizontal: false, 
            autoSpacing: false,
            pageFling: false,
            onRender: (pages) {
              setState(() {
                _totalPages = pages ?? 0;
                _isReady = true;
              });
            },
            onError: (error) {
              setState(() => _errorMessage = "File corrupted. Please clear App Data and download again.");
              try {
                final file = File(widget.filePath);
                if (file.existsSync()) file.deleteSync();
              } catch (e) {}
            },
            onPageChanged: (int? page, int? total) {
              setState(() => _currentPage = page ?? 0);
            },
          ),
          
          if (!_isReady && _errorMessage.isEmpty) 
            const Center(child: CircularProgressIndicator(color: Color(0xFFE11D48), strokeWidth: 3)),
          
          if (_errorMessage.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.broken_image_rounded, size: 60, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage, 
                      style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w700, fontSize: 15), 
                      textAlign: TextAlign.center
                    ),
                  ],
                ),
              ),
            )
        ],
      ),
    );
  }
}