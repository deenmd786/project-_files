// models/series_model.dart

class Booklet {
  final String title;
  final String url;

  const Booklet({
    required this.title,
    required this.url,
  });
}


class ExamDetails {
  final int totalQuestions;
  final int totalMarks;
  final Duration duration;
  final double passingScore; // percentage (e.g., 60.0)
  final double negativeMarking; // e.g., 0.25
  final String validity;
  final int fees;

  const ExamDetails({
    required this.totalQuestions,
    required this.totalMarks,
    required this.duration,
    required this.passingScore,
    required this.negativeMarking,
    required this.validity,
    required this.fees,
  });
}

class SeriesModel {
  final String id;          // e.g., "series1"
  final String title;       // e.g., "NISM Series I"
  final String subtitle;    // e.g., "Currency Derivatives Certification"
  
  
  // Dynamic Data Sources (Downloaded in Setup)
  final String baseUrl;      
  final String indexFilename;
  
  // Static Resources (Downloaded on Home Screen)
final List<Booklet> booklets;

  // Exam Meta Data
  final ExamDetails examDetails;

  const SeriesModel({
  required this.id,
  required this.title,
  required this.subtitle,
  required this.baseUrl,
  required this.indexFilename,
  required this.booklets,
  required this.examDetails,
});

}