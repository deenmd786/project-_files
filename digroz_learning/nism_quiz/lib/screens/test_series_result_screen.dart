import 'package:flutter/material.dart';
import '../models/series_model.dart'; 
import '../services/sound_service.dart';

class TestSeriesResultScreen extends StatefulWidget {
  final int correctAnswers;
  final int wrongAnswers;
  final int totalQuestions;
  final ExamDetails examDetails; 

  const TestSeriesResultScreen({
    Key? key,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.totalQuestions,
    required this.examDetails,
  }) : super(key: key);

  @override
  State<TestSeriesResultScreen> createState() => _TestSeriesResultScreenState();
}

class _TestSeriesResultScreenState extends State<TestSeriesResultScreen> {
  late double finalScore;
  late double percentage;
  late bool isPassed;

  @override
  void initState() {
    super.initState();
    _calculateResult();
    _playResultSound();
  }

  void _calculateResult() {
    // 1. Dynamic Negative Marking
    double rawScore = widget.correctAnswers - (widget.wrongAnswers * widget.examDetails.negativeMarking);
    finalScore = rawScore < 0 ? 0 : rawScore;
    
    // 2. Percentage Calculation
    percentage = (widget.totalQuestions > 0) 
        ? (finalScore / widget.totalQuestions) * 100 
        : 0;

    // 3. Dynamic Passing Criteria
    isPassed = percentage >= widget.examDetails.passingScore;
  }

  void _playResultSound() {
    if (isPassed) {
      SoundService.playSuccess();
    } else {
      SoundService.playFail();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Premium Color Palettes for Pass/Fail States
    final List<Color> bgGradient = isPassed 
        ? [const Color(0xFF10B981), const Color(0xFF059669), const Color(0xFF047857)] // Emerald Green
        : [const Color(0xFFF43F5E), const Color(0xFFE11D48), const Color(0xFFBE123C)]; // Rose Red
    
    final Color primaryColor = isPassed ? const Color(0xFF10B981) : const Color(0xFFE11D48);
    final IconData statusIcon = isPassed ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded;
    final String statusText = isPassed ? "EXAM PASSED" : "EXAM FAILED";
    final String subText = isPassed ? "Congratulations! Great job." : "Don't give up! Keep practicing.";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium light slate
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Exam Report", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 0.5)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- Premium Hero Header ---
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + kToolbarHeight + 20, 
                bottom: 50
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bgGradient,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Animated Icon
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(statusIcon, size: 60, color: Colors.white),
                        ),
                      );
                    }
                  ),
                  const SizedBox(height: 20),
                  Text(
                    statusText,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subText,
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 32),
                  
                  // Animated Score Counter
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: percentage),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.fastOutSlowIn,
                    builder: (context, value, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            value.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 54, 
                              fontWeight: FontWeight.w900, 
                              color: Colors.white,
                              letterSpacing: -1.5,
                            ),
                          ),
                          const Text(
                            " %",
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // --- Stats Card ---
            Transform.translate(
              offset: const Offset(0, -30), // Pulls the card up to overlap the header slightly
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey.shade100, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildStatRow("Total Questions", "${widget.totalQuestions}", Icons.format_list_numbered_rounded, Colors.blueGrey),
                        _buildDivider(),
                        _buildStatRow("Correct Answers", "${widget.correctAnswers}", Icons.check_circle_rounded, Colors.green.shade600),
                        _buildDivider(),
                        _buildStatRow("Wrong Answers", "${widget.wrongAnswers}", Icons.cancel_rounded, Colors.red.shade500),
                        _buildDivider(),
                        _buildStatRow(
                          "Unattempted", 
                          "${widget.totalQuestions - widget.correctAnswers - widget.wrongAnswers}", 
                          Icons.radio_button_unchecked_rounded, 
                          Colors.grey.shade500
                        ),
                        _buildDivider(),
                        _buildStatRow(
                          "Final Score", 
                          finalScore.toStringAsFixed(2), 
                          Icons.score_rounded, 
                          Colors.blueAccent,
                          isHighlight: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // --- Exam Rules Display ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade50.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blueGrey.shade100),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: Colors.blueGrey.shade400, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("EXAM CRITERIA APPLIED", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.blueGrey.shade500, letterSpacing: 0.5)),
                          const SizedBox(height: 8),
                          Text(
                            "Passing Score required: ${widget.examDetails.passingScore}%",
                            style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Negative Marking: -${widget.examDetails.negativeMarking} per wrong answer",
                            style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // --- Exit Button ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Return to Menu", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color, {bool isHighlight = false}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label, 
            style: TextStyle(
              fontSize: 15, 
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600, 
              color: isHighlight ? Colors.black87 : Colors.grey.shade600
            )
          )
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 20 : 18, 
            fontWeight: FontWeight.w900, 
            color: isHighlight ? color : Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}