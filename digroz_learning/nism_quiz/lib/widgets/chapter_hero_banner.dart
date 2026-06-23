import 'package:flutter/material.dart';

class ChapterHeroBanner extends StatelessWidget {
  final String mode;
  final String seriesTitle;

  const ChapterHeroBanner({Key? key, required this.mode, required this.seriesTitle}) : super(key: key);

  List<Color> get _gradientColors {
    switch (mode) {
      case 'quiz': return [const Color(0xFF2563EB), const Color(0xFF3B82F6)];
      case 'notes': return [const Color(0xFF059669), const Color(0xFF10B981)];
      case 'test_series': return [const Color(0xFFD97706), const Color(0xFFF59E0B)];
      default: return [const Color(0xFF2563EB), const Color(0xFF3B82F6)];
    }
  }

  String get _bannerLabel {
    switch (mode) {
      case 'quiz': return "CHAPTER-WISE QUIZ";
      case 'notes': return "REVISION NOTES";
      case 'test_series': return "MOCK TEST SERIES";
      default: return "STUDY MATERIAL";
    }
  }

  IconData get _heroIcon {
    switch (mode) {
      case 'quiz': return Icons.quiz_rounded;
      case 'notes': return Icons.menu_book_rounded;
      case 'test_series': return Icons.assignment_turned_in_rounded;
      default: return Icons.folder_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _gradientColors[0].withOpacity(0.3),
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
            child: Icon(_heroIcon, size: 100, color: Colors.white.withOpacity(0.1)),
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
                child: Text(
                  _bannerLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                seriesTitle,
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
    );
  }
}