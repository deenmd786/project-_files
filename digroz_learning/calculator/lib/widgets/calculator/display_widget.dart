import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../providers/calculator_provider.dart';
import '../../config/theme.dart';

class DisplayWidget extends StatelessWidget {
  const DisplayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('settings').listenable(keys: ['large_font']),
      builder: (context, box, _) {
        final bool isLargeFont = box.get('large_font', defaultValue: false);
        final double expressionSize = isLargeFont ? 32.0 : 24.0;
        final double resultSize = isLargeFont ? 64.0 : 48.0;

        return Consumer<CalculatorProvider>(
          builder: (context, calculator, child) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.glassDecoration(context), 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Expression display - Instant Update
                  SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        calculator.expression.isEmpty ? '0' : calculator.expression,
                        style: GoogleFonts.poppins(
                          fontSize: expressionSize,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Result display - Instant Update
                  SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        calculator.result,
                        style: GoogleFonts.poppins(
                          fontSize: resultSize,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}