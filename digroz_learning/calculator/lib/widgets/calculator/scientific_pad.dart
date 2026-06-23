import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/calculator_provider.dart';
import '../../config/theme.dart';

class ScientificPad extends StatelessWidget {
  const ScientificPad({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CalculatorProvider>(
      builder: (context, calculator, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scientific Functions',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    _buildFunctionButton(context, 'x²', '^2', calculator),
                    _buildFunctionButton(context, 'x³', '^3', calculator),
                    _buildFunctionButton(context, 'xʸ', '^', calculator),
                    _buildFunctionButton(context, '10ˣ', '10^', calculator),
                    _buildFunctionButton(context, '1/x', '1/', calculator),
                    _buildFunctionButton(context, '|x|', 'abs(', calculator),
                    _buildFunctionButton(context, 'n!', 'fact(', calculator),
                    _buildFunctionButton(context, 'mod', '%', calculator),
                    _buildFunctionButton(context, '(', '(', calculator),
                    _buildFunctionButton(context, ')', ')', calculator),
                    _buildFunctionButton(context, 'eˣ', 'e^', calculator),
                    _buildFunctionButton(context, '2ˣ', '2^', calculator),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFunctionButton(
    BuildContext context,
    String label,
    String value,
    CalculatorProvider calculator,
  ) {
    return GestureDetector(
      onTap: () {
        calculator.appendToExpression(value);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}