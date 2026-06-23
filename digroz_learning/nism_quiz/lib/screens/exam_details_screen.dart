import 'package:flutter/material.dart';
import '../models/series_model.dart';

class ExamDetailsScreen extends StatelessWidget {
  final SeriesModel series;

  const ExamDetailsScreen({Key? key, required this.series}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final details = series.examDetails;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium light slate background
      extendBodyBehindAppBar: true, // Allows the gradient header to flow behind the status bar
      appBar: AppBar(
        title: const Text(
          "Exam Details",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.3),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Premium Header ---
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + kToolbarHeight + 20, 
                bottom: 40, 
                left: 24, 
                right: 24
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)], // Deep to light professional blue
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Subtle background graphic
                  Positioned(
                    right: -20,
                    top: -10,
                    child: Icon(Icons.analytics_rounded, size: 100, color: Colors.white.withOpacity(0.1)),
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
                          "NISM CERTIFICATION",
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        series.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        series.subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 34),

            // --- Content Section ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Exam Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      letterSpacing: -0.5,
                    ),
                  ),
                  
                  // Grid for key details
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.1, // Adjusted for perfect squarish cards
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: [
                      _buildDetailCard(
                        "Total Questions",
                        "${details.totalQuestions}",
                        Icons.help_outline_rounded,
                        Colors.blueAccent,
                      ),
                      _buildDetailCard(
                        "Duration",
                        "${details.duration.inMinutes} min",
                        Icons.timer_rounded,
                        Colors.amber.shade600,
                      ),
                      _buildDetailCard(
                        "Passing Score",
                        "${details.passingScore.toInt()}%",
                        Icons.verified_rounded,
                        Colors.green,
                      ),
                      _buildDetailCard(
                        "Negative Marking",
                        details.negativeMarking > 0 ? "${details.negativeMarking}" : "No",
                        Icons.remove_circle_outline_rounded,
                        Colors.redAccent,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // --- Additional Details Card ---
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.blueGrey.shade50, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            Icons.event_available_rounded,
                            "Validity",
                            details.validity,
                            Colors.blueAccent,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Divider(height: 1, color: Colors.grey.shade100, thickness: 1.5),
                          ),
                          _buildInfoRow(
                            Icons.account_balance_wallet_rounded,
                            "Exam Fees",
                            "₹${details.fees}",
                            Colors.green,
                          ),
                          if (details.totalMarks > 0) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: Colors.grey.shade100, thickness: 1.5),
                            ),
                            _buildInfoRow(
                              Icons.military_tech_rounded,
                              "Total Marks",
                              "${details.totalMarks}",
                              Colors.purple,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- PREMIUM UI WIDGETS ---

  Widget _buildDetailCard(String label, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueGrey.shade50, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04), // Tinted shadow based on icon color
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}