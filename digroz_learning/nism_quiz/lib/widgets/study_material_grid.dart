import 'package:flutter/material.dart';
import 'home_menu_card.dart';
import '../models/series_model.dart';
import '../screens/chapter_list_screen.dart';

class StudyMaterialGrid extends StatelessWidget {
  final SeriesModel series;
  final String language;
  final String Function(String) translate;
  final VoidCallback onBookletTap;

  const StudyMaterialGrid({
    Key? key,
    required this.series,
    required this.language,
    required this.translate,
    required this.onBookletTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Study Material",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: -0.5),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true, 
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 0.95, 
          children: [
            HomeMenuCard(
              title: translate('practice_quiz'),
              icon: Icons.quiz_rounded,
              color: Colors.blueAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterListScreen(series: series, mode: 'quiz', language: language))),
            ),
            HomeMenuCard(
              title: translate('study_notes'),
              icon: Icons.menu_book_rounded,
              color: Colors.green,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterListScreen(series: series, mode: 'notes', language: language))),
            ),
            HomeMenuCard(
              title: translate('test_series'),
              icon: Icons.assignment_turned_in_rounded,
              color: Colors.amber.shade700,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterListScreen(series: series, mode: 'test_series', language: language))),
            ),
            HomeMenuCard(
              title: translate('workbook'),
              icon: Icons.picture_as_pdf_rounded,
              color: Colors.redAccent,
              onTap: onBookletTap,
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}