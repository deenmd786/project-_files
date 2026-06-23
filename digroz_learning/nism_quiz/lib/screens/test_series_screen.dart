import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/question_model.dart';
import '../models/series_model.dart';
import '../widgets/option_card.dart';
import 'test_series_result_screen.dart'; 
import '../services/sound_service.dart';

class TestSeriesScreen extends StatefulWidget {
  final String filePath;
  final ExamDetails examDetails;

  const TestSeriesScreen({
    Key? key, 
    required this.filePath, 
    required this.examDetails
  }) : super(key: key);

  @override
  State<TestSeriesScreen> createState() => _TestSeriesScreenState();
}

class _TestSeriesScreenState extends State<TestSeriesScreen> {
  List<Question> _questions = [];
  bool _isLoading = true;
  String _errorMessage = '';

  late List<bool> _isAnsweredList;
  late List<int?> _selectedOptionIndexList;
  late List<bool> _showHintList;
  
  late PageController _pageController; 
  int _currentIndex = 0;
  
  int _correctCount = 0;
  int _wrongCount = 0;

  Timer? _timer;
  late Duration _remainingTime;

  // Theme color for Test Series to match your previous screen logic
  final Color primaryAccent = Colors.orange.shade700;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.examDetails.duration;
    _pageController = PageController();
    _loadQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      String response;
      if (widget.filePath.startsWith("http")) {
        final httpResponse = await http.get(Uri.parse(widget.filePath));
        response = httpResponse.body;
      } else {
        response = await File(widget.filePath).readAsString();
      }

      final dynamic decodedData = json.decode(response);
      List<dynamic> questionList = (decodedData is Map && decodedData.containsKey('questions')) 
          ? decodedData['questions'] 
          : decodedData;

      _questions = questionList.map((i) => Question.fromJson(i)).toList();

      _isAnsweredList = List.generate(_questions.length, (index) => false);
      _selectedOptionIndexList = List.generate(_questions.length, (index) => null);
      _showHintList = List.generate(_questions.length, (index) => false);

      setState(() => _isLoading = false);
      _startTimer();

    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        setState(() {
          _remainingTime -= const Duration(seconds: 1);
        });
      } else {
        _timer?.cancel();
        _finishExam();
      }
    });
  }

  void _finishExam() {
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TestSeriesResultScreen(
          correctAnswers: _correctCount,
          wrongAnswers: _wrongCount,
          totalQuestions: _questions.length,
          examDetails: widget.examDetails,
        ),
      ),
    );
  }

  String get _formattedTime {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(_remainingTime.inHours);
    final minutes = twoDigits(_remainingTime.inMinutes.remainder(60));
    final seconds = twoDigits(_remainingTime.inSeconds.remainder(60));
    
    return _remainingTime.inHours > 0 
        ? "$hours:$minutes:$seconds" 
        : "$minutes:$seconds";
  }

  void _checkAnswer(int questionIndex, int selectedIndex) {
    if (_isAnsweredList[questionIndex]) return;
    
    bool isCorrect = _questions[questionIndex].options[selectedIndex].isCorrect;
    
    if (isCorrect) {
      SoundService.playCorrect();
      _correctCount++;
    } else {
      SoundService.playWrong();
      _wrongCount++;
    }

    setState(() {
      _isAnsweredList[questionIndex] = true;
      _selectedOptionIndexList[questionIndex] = selectedIndex;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400), 
        curve: Curves.fastOutSlowIn, // Smoother modern curve
      );
    } else {
      _finishExam(); 
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400), 
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: primaryAccent, strokeWidth: 3)),
      );
    }
    
    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red))),
      );
    }

    final isTimeRunningOut = _remainingTime.inMinutes < 5;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Premium off-white background
      appBar: AppBar(
        title: Text(
          "Question ${_currentIndex + 1} of ${_questions.length}",
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 16),
        ), 
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        actions: [
          _buildTimerPill(isTimeRunningOut),
        ],
      ),
      body: Column(
        children: [
          // Premium thin progress bar
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8), 
              bottomRight: Radius.circular(8)
            ),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length, 
              color: primaryAccent,
              backgroundColor: Colors.grey.shade200,
              minHeight: 4,
            ),
          ),
          
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                return _buildQuestionPage(index);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildQuestionPage(int pageIndex) {
    final currentQuestion = _questions[pageIndex];
    final isAnswered = _isAnsweredList[pageIndex];
    final selectedOptionIndex = _selectedOptionIndexList[pageIndex];
    final showHint = _showHintList[pageIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            currentQuestion.questionText, 
            style: const TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              height: 1.5,
              letterSpacing: -0.3,
            )
          ),
          const SizedBox(height: 16),

          if (currentQuestion.hint.isNotEmpty) ...[
            _buildHintToggle(pageIndex, showHint),
            if (showHint) _buildHintBox(currentQuestion.hint),
          ],

          const SizedBox(height: 32),

          ...currentQuestion.options.asMap().entries.map((entry) {
            return OptionCard(
              text: entry.value.text,
              isSelected: entry.key == selectedOptionIndex,
              isCorrect: entry.value.isCorrect,
              isAnswered: isAnswered,
              onTap: () => _checkAnswer(pageIndex, entry.key),
            );
          }).toList(),

          if (isAnswered) ...[
            const SizedBox(height: 24),
            _buildExplanationBox(currentQuestion.explanation),
            const SizedBox(height: 40), 
          ],
        ],
      ),
    );
  }

  Widget _buildTimerPill(bool warning) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(right: 16.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: warning ? Colors.red.withOpacity(0.1) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: warning ? Colors.red.withOpacity(0.3) : Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, color: warning ? Colors.red : Colors.black87, size: 16),
              const SizedBox(width: 6),
              Text(
                _formattedTime,
                style: TextStyle(
                  color: warning ? Colors.red : Colors.black87, 
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()], // Keeps timer numbers from jumping
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHintToggle(int pageIndex, bool showHint) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        setState(() {
          _showHintList[pageIndex] = !showHint;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(showHint ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded, color: primaryAccent, size: 18),
            const SizedBox(width: 6),
            Text(
              showHint ? "Hide Hint" : "Show Hint",
              style: TextStyle(color: primaryAccent, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintBox(String hint) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("💡 ", style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              hint,
              style: TextStyle(color: Colors.amber.shade900, fontStyle: FontStyle.italic, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationBox(String explanation) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: Colors.blueGrey.shade400),
              const SizedBox(width: 8),
              Text(
                "EXPLANATION", 
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.blueGrey.shade400, letterSpacing: 1.0)
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            explanation,
            style: TextStyle(color: Colors.grey.shade800, height: 1.6, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, -5))
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentIndex > 0) ...[
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _previousQuestion,
                    child: const Icon(Icons.arrow_back_rounded, size: 22),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _nextQuestion, 
                  child: Text(
                    _currentIndex == _questions.length - 1 ? "Submit Exam" : "Next Question",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  )
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}