import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

// Services & Models
import '../services/wallet_service.dart';
import '../models/series_model.dart';
import '../services/download_helper.dart'; 

// Screens
import 'pdf_viewer_screen.dart';
import 'chapter_quiz_screen.dart'; 
import 'test_series_screen.dart';  
import 'note_viewer_screen.dart'; 
import 'wallet_screen.dart'; 

// Widgets
import '../widgets/chapter_hero_banner.dart';
import '../widgets/chapter_premium_tile.dart';
import '../widgets/secure_transaction_overlay.dart';
import '../widgets/unlock_test_dialog.dart';
import '../widgets/insufficient_crystals_dialog.dart';

class ChapterListScreen extends StatefulWidget {
  final SeriesModel series;
  final String mode; // "quiz", "notes", or "test_series"
  final String language; // "en" or "hi" 

  const ChapterListScreen({
    Key? key, 
    required this.series, 
    required this.mode,
    required this.language, 
  }) : super(key: key);

  @override
  State<ChapterListScreen> createState() => _ChapterListScreenState();
}

class _ChapterListScreenState extends State<ChapterListScreen> {
  final WalletService _walletService = WalletService();
  final DownloadHelper _downloadHelper = DownloadHelper(); 
  
  List<dynamic> _chapters = [];
  List<dynamic> _unlockedTests = []; 
  int _currentCrystals = 0; 
  final Set<int> _downloadingIndices = {};

  bool _isLoading = true;
  bool _isProcessingTransaction = false;
  String _errorMessage = "";

  // --- DYNAMIC THEMING GETTERS ---
  Color get _themeColor {
    switch (widget.mode) {
      case 'quiz': return const Color(0xFF3B82F6);
      case 'notes': return const Color(0xFF10B981);
      case 'test_series': return const Color.fromARGB(255, 226, 162, 53);
      default: return const Color(0xFF3B82F6);
    }
  }

  String get _title {
    switch (widget.mode) {
      case 'quiz': return "Practice Quiz";
      case 'notes': return "Study Notes";
      case 'test_series': return "Mock Tests";
      default: return "Content";
    }
  }

  IconData get _modeIcon {
    switch (widget.mode) {
      case 'quiz': return Icons.quiz_rounded;
      case 'notes': return Icons.description_rounded;
      case 'test_series': return Icons.assignment_rounded;
      default: return Icons.folder_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await _loadLocalIndex();
      
      if (widget.mode == 'test_series') {
        final walletData = await _walletService.getWalletData();
        _unlockedTests = walletData['unlockedTests'] ?? [];
        _currentCrystals = walletData['crystals'] ?? 0; 
      }
      
      setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() { _errorMessage = "Error loading data: $e"; _isLoading = false; });
    }
  }

  Future<void> _loadLocalIndex() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${widget.series.id}/index.json');
    
    if (await file.exists()) {
      final jsonString = await file.readAsString();
      _chapters = jsonDecode(jsonString);
    } else {
      throw Exception("Menu not found. Please refresh the series.");
    }
  }

  // --- INTERACTION LOGIC ---
  Future<void> _handleItemTap(int index, bool isLocked, bool isDownloaded, String name, String testId, String relativePath) async {
    if (isLocked) {
      if (_currentCrystals < 5) {
        _showInsufficientCrystalsDialog();
      } else {
        _showUnlockDialog(testId, name);
      }
      return;
    }

    if (!isDownloaded) {
      setState(() => _downloadingIndices.add(index)); 
      bool success = await _downloadHelper.downloadSingleFile(widget.series.baseUrl, widget.series.id, relativePath);

      if (mounted) {
         setState(() => _downloadingIndices.remove(index)); 
         if (success) {
           setState(() {}); 
         } else {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
               content: const Text("Download failed. Check internet.", style: TextStyle(fontWeight: FontWeight.bold)),
               backgroundColor: Colors.redAccent,
               behavior: SnackBarBehavior.floating,
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
             )
           );
         }
      }
      return;
    }

    final fullPath = await _downloadHelper.getLocalPath(widget.series.id, relativePath);
    _openFile(fullPath, name, relativePath);
  }

  // ❌ REMOVED: AdManager wrapper. Navigates directly now.
  void _openFile(String fullPath, String title, String relativePath) {
    bool isPdf = relativePath.toLowerCase().endsWith('.pdf');
    
    if (widget.mode == 'notes') {
      if (isPdf) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => PdfViewerScreen(filePath: fullPath, title: title)));
      } else {
        Navigator.push(context, MaterialPageRoute(builder: (context) => NoteViewerScreen(filePath: fullPath, title: title)));
      }
    } else if (widget.mode == 'test_series') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => TestSeriesScreen(filePath: fullPath, examDetails: widget.series.examDetails)));
    } else if (widget.mode == 'quiz') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => ChapterQuizScreen(filePath: fullPath, examDetails: widget.series.examDetails)));
    }
  }

  // --- DIALOG MANAGERS ---
  void _showUnlockDialog(String testId, String testName) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Unlock",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: UnlockTestDialog(
              testName: testName,
              currentCrystals: _currentCrystals,
              themeColor: _themeColor,
              onConfirm: () async {
                setState(() => _isProcessingTransaction = true);
                bool success = await _walletService.unlockTest(testId);
                
                if (mounted) {
                  setState(() => _isProcessingTransaction = false);
                  if (success) {
                    await _loadData(); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Colors.white),
                            SizedBox(width: 12),
                            Text("Test Unlocked Successfully!", style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(20),
                      )
                    );
                  } else {
                    _showInsufficientCrystalsDialog();
                  }
                }
              },
            ),
          ),
        );
      },
    );
  }

  void _showInsufficientCrystalsDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Insufficient",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: InsufficientCrystalsDialog(
              onGetCrystals: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WalletScreen(openStoreDirectly: true)),
                ).then((_) => _loadData());
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(_title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.3)),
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
      body: Stack(
        children: [
          Column(
            children: [
              if (!_isLoading && _errorMessage.isEmpty)
                ChapterHeroBanner(mode: widget.mode, seriesTitle: widget.series.title),
              Expanded(child: _buildBody()),
            ],
          ),
          if (_isProcessingTransaction) const SecureTransactionOverlay(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _themeColor, strokeWidth: 3),
            const SizedBox(height: 16),
            Text("Loading content...", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }
    
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 60, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(_errorMessage, textAlign: TextAlign.center, style: TextStyle(color: Colors.red.shade400, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }

    if (_chapters.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text("No content found.", style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      physics: const BouncingScrollPhysics(),
      itemCount: _chapters.length,
      itemBuilder: (context, index) {
        final chapter = _chapters[index];
        final name = chapter['name'] ?? "Chapter ${index + 1}";
        
        bool isTestItem = chapter['is_test_series'] == true;
        if (widget.mode == "test_series" && !isTestItem) return const SizedBox.shrink();
        if ((widget.mode == "quiz" || widget.mode == "notes") && isTestItem) return const SizedBox.shrink();

        String? relativePath;
        dynamic fileData = widget.mode == "notes" ? chapter['note_file'] : chapter['quiz_file'];

        if (fileData is Map) {
          relativePath = fileData[widget.language] ?? fileData['en'];
        } else if (fileData is String) {
          relativePath = fileData;
        }

        if (relativePath == null || relativePath.isEmpty) return const SizedBox.shrink();

        bool isLocked = false;
        String testId = "${widget.series.id}_test_$index"; 
        if (widget.mode == 'test_series' && index > 0 && !_unlockedTests.contains(testId)) {
          isLocked = true;
        }

        return FutureBuilder<bool>(
          future: _downloadHelper.isFileDownloaded(widget.series.id, relativePath),
          builder: (context, snapshot) {
            bool isDownloaded = snapshot.data ?? false;
            bool isDownloading = _downloadingIndices.contains(index);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: ChapterPremiumTile(
                index: index,
                name: name,
                isLocked: isLocked,
                isDownloaded: isDownloaded,
                isDownloading: isDownloading,
                themeColor: _themeColor,
                modeIcon: _modeIcon,
                onTap: () => _handleItemTap(index, isLocked, isDownloaded, name, testId, relativePath!),
              ),
            );
          },
        );
      },
    );
  }
}