import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../providers/calculator_provider.dart';
import '../../config/theme.dart';

class KeypadWidget extends StatelessWidget {
  final bool isScientificMode;

  const KeypadWidget({
    super.key,
    required this.isScientificMode,
  });

  Future<void> _playFeedback() async {
    final settingsBox = Hive.box('settings');
    
    if (settingsBox.get('sound', defaultValue: false)) {
      try {
        final player = AudioPlayer();
        await player.play(AssetSource('audio/click.mp3')); 
      } catch (e) {
        debugPrint('Sound error: $e');
      }
    }
    
    if (settingsBox.get('haptics', defaultValue: true)) {
      try {
        if (await Vibration.hasVibrator()) {
          Vibration.vibrate(duration: 20, amplitude: 40);
        }
      } catch (e) {
        debugPrint('Haptic error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalculatorProvider>(
      builder: (context, calculator, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            children: [
              if (isScientificMode) ...[
                _buildScientificRow(context, calculator),
                const SizedBox(height: 12),
              ],
              // Expanded forces the grid to fill the remaining space evenly
              Expanded(
                child: _buildMainKeypad(context, calculator),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScientificRow(BuildContext context, CalculatorProvider calculator) {
    final scientificKeys = [
      {'label': 'sin', 'value': 'sin('},
      {'label': 'cos', 'value': 'cos('},
      {'label': 'tan', 'value': 'tan('},
      {'label': 'log', 'value': 'log('},
      {'label': 'ln', 'value': 'ln('},
      {'label': '√', 'value': 'sqrt('},
      {'label': 'π', 'value': 'π'},
      {'label': 'e', 'value': 'e'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: scientificKeys.map((key) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildScientificButton(context, key['label']!, key['value']!, calculator),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildScientificButton(BuildContext context, String label, String value, CalculatorProvider calculator) {
    return GestureDetector(
      onTap: () {
        _playFeedback(); 
        calculator.appendToExpression(value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMainKeypad(BuildContext context, CalculatorProvider calculator) {
    final buttons = [
      ['C', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['±', '0', '.', '='],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            // Dynamically calculate aspect ratio so it fills the screen perfectly
            childAspectRatio: (constraints.maxWidth / 4) / (constraints.maxHeight / 5),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: 20,
          itemBuilder: (context, index) {
            int row = index ~/ 4;
            int col = index % 4;
            return _buildCalculatorButton(context, buttons[row][col], calculator);
          },
        );
      }
    );
  }

  Widget _buildCalculatorButton(BuildContext context, String text, CalculatorProvider calculator) {
    Color buttonColor;
    Color textColor;

    if (text == '=') {
      buttonColor = Theme.of(context).colorScheme.primary;
      textColor = Theme.of(context).colorScheme.onPrimary;
    } else if (text == 'C' || text == '⌫') {
      buttonColor = Theme.of(context).colorScheme.errorContainer;
      textColor = Theme.of(context).colorScheme.onErrorContainer;
    } else if (['÷', '×', '-', '+', '%'].contains(text)) {
      buttonColor = Theme.of(context).colorScheme.secondaryContainer;
      textColor = Theme.of(context).colorScheme.onSecondaryContainer;
    } else {
      buttonColor = Theme.of(context).colorScheme.surface;
      textColor = Theme.of(context).colorScheme.onSurface;
    }

    return GestureDetector(
      onTap: () {
        _playFeedback(); 
        _handleButtonPress(context, text, calculator);
      },
      child: Container(
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: text == '=' ? 28 : 24,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  void _handleButtonPress(BuildContext context, String text, CalculatorProvider calculator) {
    switch (text) {
      case 'C': calculator.clear(); break;
      case '⌫': calculator.deleteLast(); break;
      case '=': calculator.calculate(); break;
      case '±': calculator.toggleSign(); break;
      default: calculator.appendToExpression(text);
    }
  }
}