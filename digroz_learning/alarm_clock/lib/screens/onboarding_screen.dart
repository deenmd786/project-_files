import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import '../config/routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Welcome to\nBrain Alarm Pro',
      'description': 'Say goodbye to oversleeping. We make sure your brain is fully awake before the alarm stops ringing.',
      'icon': Icons.alarm_on_rounded,
      'color': AppConstants.primaryColor,
    },
    {
      'title': 'Wake Up Your Brain',
      'description': 'To dismiss your alarm, you must complete a wake-up challenge. No more mindless snoozing!',
      'icon': Icons.psychology_rounded,
      'color': AppConstants.secondaryColor,
      'challenges': [
        {'name': 'Math', 'icon': Icons.calculate_rounded},
        {'name': 'Memory', 'icon': Icons.memory_rounded},
        {'name': 'Pattern', 'icon': Icons.pattern_rounded},
        {'name': 'Puzzle', 'icon': Icons.extension_rounded},
        {'name': 'Typing', 'icon': Icons.keyboard_rounded},
        {'name': 'Shake', 'icon': Icons.vibration_rounded},
      ]
    },
    {
      'title': 'Fully Customizable',
      'description': 'Set your favorite sounds, adjust difficulty levels, and create a morning routine that actually works for you.',
      'icon': Icons.tune_rounded,
      'color': AppConstants.alarmColor,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    HapticFeedback.lightImpact();
    if (_currentPage == _pages.length - 1) {
      _completeOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    // 🔴 Mark onboarding as complete so it never shows again!
    await prefs.setBool(AppConstants.firstLaunchKey, false);
    
    if (!mounted) return;
    
    // 🔴 Replace the screen so the user cannot swipe "back" into onboarding
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).colorScheme.background;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // --- SKIP BUTTON ---
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0, right: 16.0),
                child: TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _completeOnboarding();
                  },
                  child: Text(
                    'Skip',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),

            // --- PAGE CONTENT ---
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animated Hero Icon
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutBack,
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: page['color'].withOpacity(0.15),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: page['color'].withOpacity(0.2),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: Icon(
                            page['icon'],
                            size: 100,
                            color: page['color'],
                          ),
                        ),
                        const SizedBox(height: 56),
                        
                        // Title
                        Text(
                          page['title'],
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        
                        // Description
                        Text(
                          page['description'],
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: textColor.withOpacity(0.7),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        // Optional Challenge Chips (Only shown on Page 2)
                        if (page.containsKey('challenges')) ...[
                          const SizedBox(height: 32),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: (page['challenges'] as List).map((challenge) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(challenge['icon'], size: 18, color: textColor.withOpacity(0.8)),
                                    const SizedBox(width: 8),
                                    Text(
                                      challenge['name'],
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: textColor.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          )
                        ]
                      ],
                    ),
                  );
                },
              ),
            ),

            // --- BOTTOM NAVIGATION ---
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dot Indicators
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? _pages[_currentPage]['color']
                              : textColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  // Next / Get Started Button
                  ElevatedButton(
                    onPressed: _onNextPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pages[_currentPage]['color'],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}