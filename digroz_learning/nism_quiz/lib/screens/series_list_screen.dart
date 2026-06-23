import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nism_exam_prep/models/series_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ For personalized greeting
import '../data/series_data.dart';
import 'series_setup_screen.dart';
import 'home_screen.dart';

class SeriesListScreen extends StatefulWidget {
  const SeriesListScreen({Key? key}) : super(key: key);

  @override
  State<SeriesListScreen> createState() => _SeriesListScreenState();
}

class _SeriesListScreenState extends State<SeriesListScreen> with SingleTickerProviderStateMixin {
  final Set<String> _downloadedSeries = {};
  bool _isLoading = true;
  String _userName = "Student"; // Personalization
  
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    // Shimmer setup for loading state
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _initializeData();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    // 1. Get user name for greeting
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? "Student";
    
    // 2. Check for downloaded series
    final directory = await getApplicationDocumentsDirectory();
    final Set<String> foundIds = {};

    for (var series in allSeriesData) {
      final file = File('${directory.path}/${series.id}/index.json');
      if (await file.exists()) {
        foundIds.add(series.id);
      }
    }

    if (mounted) {
      setState(() {
        _userName = name;
        _downloadedSeries.addAll(foundIds);
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshList() async {
    setState(() => _isLoading = true);
    _downloadedSeries.clear();
    await _initializeData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // Soft background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hi, $_userName 👋",
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13, // Reduced from 14
                fontWeight: FontWeight.normal,
              ),
            ),
            const Text(
              "Select Your Exam",
              style: TextStyle(
                color: Colors.black87,
                fontSize: 18, // Reduced from 20
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black54, size: 22),
            onPressed: _refreshList,
          )
        ],
      ),
      body: _isLoading 
        ? _buildSkeletonList() 
        : _buildExamList(),
    );
  }

  // ==========================================
  // REAL CONTENT LIST
  // ==========================================
  Widget _buildExamList() {
    return RefreshIndicator(
      onRefresh: _refreshList,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 40),
        physics: const BouncingScrollPhysics(),
        itemCount: allSeriesData.length,
        itemBuilder: (context, index) {
          final series = allSeriesData[index];
          final bool isDownloaded = _downloadedSeries.contains(series.id);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16), // Reduced from 24
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03), // Softer shadow
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _handleSeriesTap(series, isDownloaded),
                child: Padding(
                  padding: const EdgeInsets.all(16), // Reduced from 20
                  child: Row(
                    children: [
                      // 1. Icon Container
                      Container(
                        padding: const EdgeInsets.all(12), // Reduced from 16
                        decoration: BoxDecoration(
                          color: isDownloaded 
                              ? Colors.green.withOpacity(0.1) 
                              : Colors.blueAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isDownloaded ? Icons.menu_book_rounded : Icons.cloud_download_rounded, 
                          color: isDownloaded ? Colors.green : Colors.blueAccent,
                          size: 24, // Reduced from 28
                        ),
                      ),
                      const SizedBox(width: 14),
                      
                      // 2. Text Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              series.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold, 
                                fontSize: 16, // Reduced from 18
                                color: Colors.black87,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4), // Tighter spacing
                            Text(
                              series.subtitle,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12, // Reduced from 13
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // 3. Action Arrow / Button
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.all(8), // Reduced from 10
                        decoration: BoxDecoration(
                          color: isDownloaded ? Colors.grey.shade100 : Colors.blueAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isDownloaded ? Icons.arrow_forward_ios_rounded : Icons.download_rounded,
                          size: 14, // Reduced from 16
                          color: isDownloaded ? Colors.black54 : Colors.white,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // CLICK LOGIC
  // ==========================================
  Future<void> _handleSeriesTap(SeriesModel series, bool isDownloaded) async {
    if (isDownloaded) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(series: series)),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SeriesSetupScreen(series: series),
        ),
      );
      _refreshList(); 
    }
  }

  // ==========================================
  // SKELETON LOADER
  // ==========================================
  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6, // Increased to fill screen better with smaller items
      itemBuilder: (context, index) {
        return FadeTransition(
          opacity: Tween<double>(begin: 0.4, end: 1.0).animate(_shimmerController),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                // Skeleton Icon
                Container(
                  width: 48, height: 48, // Reduced to match new icon size
                  decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                ),
                const SizedBox(width: 14),
                // Skeleton Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 140, height: 16, color: Colors.grey.shade200),
                      const SizedBox(height: 8),
                      Container(width: double.infinity, height: 10, color: Colors.grey.shade200),
                      const SizedBox(height: 6),
                      Container(width: 100, height: 10, color: Colors.grey.shade200),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}