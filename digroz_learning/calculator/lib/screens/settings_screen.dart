import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../providers/theme_provider.dart';
import 'privacy_policy_screen.dart'; // FIX: Added this import!

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsBox = Hive.box('settings');
  
  late bool _hapticEnabled;
  late bool _soundEnabled;
  late bool _autoCalculateEnabled;

  @override
  void initState() {
    super.initState();
    _hapticEnabled = _settingsBox.get('haptics', defaultValue: true);
    _soundEnabled = _settingsBox.get('sound', defaultValue: false);
    _autoCalculateEnabled = _settingsBox.get('auto_calc', defaultValue: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface, 
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildAppearanceSection(),
                      const SizedBox(height: 24),
                      _buildCalculatorSection(),
                      const SizedBox(height: 24),
                      _buildAboutSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_rounded),
          ),
          const SizedBox(width: 8),
          Text(
            'Settings',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection() {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return _buildSectionCard(
          title: 'Appearance',
          icon: Icons.palette_rounded,
          children: [
            SwitchListTile(
              title: Text(
                'Dark Mode',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Switch between light and dark themes',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeProvider.toggleTheme(); 
              },
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        );
      },
    );
  }

  Widget _buildCalculatorSection() {
    return _buildSectionCard(
      title: 'Calculator',
      icon: Icons.calculate_rounded,
      children: [
        SwitchListTile(
          title: Text(
            'Haptic Feedback',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            'Vibrate on button press',
            style: GoogleFonts.inter(fontSize: 12),
          ),
          value: _hapticEnabled,
          onChanged: (value) {
            setState(() => _hapticEnabled = value);
            _settingsBox.put('haptics', value); 
          },
          activeColor: Theme.of(context).colorScheme.primary,
        ),
        const Divider(),
        SwitchListTile(
          title: Text(
            'Sound Effects',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            'Play sounds on interactions',
            style: GoogleFonts.inter(fontSize: 12),
          ),
          value: _soundEnabled,
          onChanged: (value) {
            setState(() => _soundEnabled = value);
            _settingsBox.put('sound', value); 
          },
          activeColor: Theme.of(context).colorScheme.primary,
        ),
        const Divider(),
        SwitchListTile(
          title: Text(
            'Auto-calculate',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            'Calculate as you type',
            style: GoogleFonts.inter(fontSize: 12),
          ),
          value: _autoCalculateEnabled,
          onChanged: (value) {
            setState(() => _autoCalculateEnabled = value);
            _settingsBox.put('auto_calc', value);
          },
          activeColor: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSectionCard(
      title: 'About',
      icon: Icons.info_rounded,
      children: [
        ListTile(
          title: Text(
            'Privacy Policy',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
            );
          },
        ),
        const Divider(),
        ListTile(
          title: Text(
            'Rate the App',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              return const Icon(
                Icons.star_rounded,
                color: Colors.amber,
                size: 20,
              );
            }),
          ),
          onTap: () {
            // Implement rate app functionality
          },
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children, 
  }) {
    return Container(
      // Keep the container ONLY for the shadow
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // FIX: Wrap the inside with a Material widget to support ListTile ripples
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias, // Keeps ripples inside the rounded corners
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}