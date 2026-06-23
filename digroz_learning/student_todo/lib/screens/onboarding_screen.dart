import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Make sure these imports point to your actual project folders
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

  // 👇 UPDATED: Tailored specifically for a Todo / Task App
  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Track Your Tasks',
      'subtitle': 'Easily create, organize, and manage your daily to-dos in one beautiful, distraction-free space.',
      'icon': Icons.task_alt_rounded, // Task icon
    },
    {
      'title': 'Plan Ahead',
      'subtitle': 'Use the built-in calendar to schedule upcoming tasks and never miss an important deadline again.',
      'icon': Icons.calendar_month_rounded, // Matches your home screen calendar button
    },
    {
      'title': 'Achieve More',
      'subtitle': 'Filter your priorities, clear your mind, and boost your daily productivity with ease.',
      'icon': Icons.trending_up_rounded, // Productivity icon
    },
  ];

  Future<void> _completeOnboarding() async {
    // Save flag so onboarding doesn't show again
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (mounted) {
      // Navigate to your Todo home screen
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          // Premium fade gradient matching your app
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.15),
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.4],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip Button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    child: const Text('Skip', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ).animate().fadeIn(delay: 200.ms),
              ),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemCount: _onboardingData.length,
                  itemBuilder: (context, index) {
                    return OnboardingPage(
                      data: _onboardingData[index],
                      isCurrentPage: _currentPage == index,
                    );
                  },
                ),
              ),

              // Bottom Navigation & Indicators
              Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Dot Indicators
                    Row(
                      children: List.generate(
                        _onboardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: _currentPage == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),

                    // Next / Get Started Button
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _currentPage == _onboardingData.length - 1
                          ? ElevatedButton(
                              key: const ValueKey('start'),
                              onPressed: _completeOnboarding,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                elevation: 4,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            )
                          : FloatingActionButton(
                              key: const ValueKey('next'),
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOutCubic,
                                );
                              },
                              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                              foregroundColor: Theme.of(context).colorScheme.primary,
                              elevation: 0,
                              child: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isCurrentPage;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.isCurrentPage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Glassy Icon Container
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  blurRadius: 30,
                  spreadRadius: 10,
                )
              ],
            ),
            child: Icon(
              data['icon'],
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
          ).animate(target: isCurrentPage ? 1 : 0)
           .scale(begin: const Offset(0.8, 0.8), duration: 400.ms, curve: Curves.easeOutBack)
           .fadeIn(),
           
          const SizedBox(height: 48),
          
          Text(
            data['title'],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).animate(target: isCurrentPage ? 1 : 0)
           .slideY(begin: 0.2, duration: 400.ms, delay: 100.ms)
           .fadeIn(),
           
          const SizedBox(height: 16),
          
          Text(
            data['subtitle'],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ).animate(target: isCurrentPage ? 1 : 0)
           .slideY(begin: 0.2, duration: 400.ms, delay: 200.ms)
           .fadeIn(),
        ],
      ),
    );
  }
}