import 'dart:async';
import 'package:flutter/material.dart';
import '../models/series_model.dart';
import '../services/sound_service.dart';
import '../services/wallet_service.dart'; 

class ChapterResultScreen extends StatefulWidget {
  final int correctAnswers;
  final int wrongAnswers;
  final int totalQuestions;
  final ExamDetails examDetails;

  const ChapterResultScreen({
    Key? key,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.totalQuestions,
    required this.examDetails,
  }) : super(key: key);

  @override
  State<ChapterResultScreen> createState() => _ChapterResultScreenState();
}

class _ChapterResultScreenState extends State<ChapterResultScreen> {
  late double finalScore;
  late double percentage;
  late bool isPassed;

  @override
  void initState() {
    super.initState();
    _calculateResult();
    _playResultSound();
    
    // Check for Reward on Init
    if (isPassed) {
      _giveReward();
    }
  }

  void _calculateResult() {
    double rawScore = widget.correctAnswers - (widget.wrongAnswers * widget.examDetails.negativeMarking);
    finalScore = rawScore < 0 ? 0 : rawScore;
    
    percentage = (widget.totalQuestions > 0) 
        ? (finalScore / widget.totalQuestions) * 100 
        : 0;

    isPassed = percentage >= widget.examDetails.passingScore;
  }

  void _playResultSound() {
    if (isPassed) {
      SoundService.playSuccess();
    } else {
      SoundService.playFail();
    }
  }

  // Reward Logic
  Future<void> _giveReward() async {
    print("Attempting to add gold...");
    bool success = await WalletService().addGold(10);
    
    if (success && mounted) {
      print("Gold added!");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.stars_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text("Awesome! You earned +10 Gold! 🟡", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          backgroundColor: Colors.amber.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(20),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Premium Color Palettes for Pass/Fail States
    final List<Color> bgGradient = isPassed 
        ? [const Color(0xFF10B981), const Color(0xFF059669)] // Emerald Green
        : [const Color(0xFFF43F5E), const Color(0xFFE11D48)]; // Rose Red
    
    final Color primaryColor = isPassed ? const Color(0xFF10B981) : const Color(0xFFE11D48);
    
    String message;
    IconData icon;

    if (isPassed) {
      if (percentage >= 80) {
        message = "Excellent Work!";
        icon = Icons.workspace_premium_rounded;
      } else {
        message = "You Passed!";
        icon = Icons.check_circle_rounded;
      }
    } else {
      message = "Keep Practicing";
      icon = Icons.replay_circle_filled_rounded;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium light slate
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Practice Result", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // --- Premium Hero Header ---
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 20, 
              bottom: 40
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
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
                  duration: const Duration(milliseconds: 600),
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
                        child: Icon(icon, size: 60, color: Colors.white),
                      ),
                    );
                  }
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  "Score: ${finalScore.toStringAsFixed(1)} / ${widget.totalQuestions}",
                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 24),
                
                // Animated Percentage Counter
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: percentage),
                  duration: const Duration(milliseconds: 1200),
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
                            fontSize: 48, 
                            fontWeight: FontWeight.w900, 
                            color: Colors.white,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const Text(
                          " %",
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // --- Reward Badge (Overlapping the header) ---
          if (isPassed)
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.amber.shade300, width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.amber.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monetization_on_rounded, color: Colors.amber.shade600, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      "+10 Gold Earned",
                      style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: 24), // Spacer if no badge

          // --- Stats Grid ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildStatBox("Correct", widget.correctAnswers, Icons.check_circle_rounded, Colors.green),
                const SizedBox(width: 16),
                _buildStatBox("Wrong", widget.wrongAnswers, Icons.cancel_rounded, Colors.red),
                const SizedBox(width: 16),
                _buildStatBox(
                  "Skipped", 
                  widget.totalQuestions - widget.correctAnswers - widget.wrongAnswers, 
                  Icons.remove_circle_outline_rounded, 
                  Colors.grey.shade500
                ),
              ],
            ),
          ),

          const Spacer(),

          // --- Rules Info Pill ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Passing criteria: ${widget.examDetails.passingScore.toInt()}%  •  Negative marking: -${widget.examDetails.negativeMarking}",
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),

          // --- Action Buttons ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text("Practice Again", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(context), 
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blueGrey.shade700,
                      side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    child: const Text("Back to Home", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Premium Stat Box ---
  Widget _buildStatBox(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: Column(
          children: [
            Icon(icon, color: color.withOpacity(0.8), size: 24),
            const SizedBox(height: 8),
            Text(
              "$value",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.5),
            ),
            const SizedBox(height: 4),
            Text(
              label, 
              style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500, fontWeight: FontWeight.w700)
            ),
          ],
        ),
      ),
    );
  }
}