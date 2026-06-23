  import 'package:flutter/material.dart';
  import 'package:flutter_animate/flutter_animate.dart';
  import '../widgets/common/banner_ad_widget.dart'; 
  import '../config/constants.dart';

  // Import our newly extracted widgets
  import '../widgets/settings/settings_components.dart';
  import '../widgets/settings/settings_sections.dart';

  class SettingsScreen extends StatelessWidget {
    const SettingsScreen({super.key});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primary.withOpacity(0.08),
                Theme.of(context).colorScheme.surface,
              ],
              stops: const [0.0, 0.3],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SettingsAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 8),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const AppearanceSection()
                            .animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
                        const SizedBox(height: 24),
                        const NotificationsSection()
                            .animate().fadeIn(duration: 400.ms, delay: 50.ms).slideY(begin: 0.05),
                        const SizedBox(height: 24),
                        const TaskDefaultsSection()
                            .animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.05),
                        const SizedBox(height: 24),
                        const BackupSection()
                            .animate().fadeIn(duration: 400.ms, delay: 150.ms).slideY(begin: 0.05),
                        const SizedBox(height: 24),
                        const AboutSection()
                            .animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.05),
                        const SizedBox(height: 40), 
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const BottomBannerAd(), 
      );
    }
  }