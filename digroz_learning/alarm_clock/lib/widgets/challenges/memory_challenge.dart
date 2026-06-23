import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class MemoryChallengeWidget extends StatefulWidget {
  final MemoryChallenge challenge;
  final Function(List<int>) onAnswer;
  final VoidCallback? onWrong; 
  
  const MemoryChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
    this.onWrong,
  });
  
  @override
  State<MemoryChallengeWidget> createState() => _MemoryChallengeWidgetState();
}

class _MemoryChallengeWidgetState extends State<MemoryChallengeWidget> with SingleTickerProviderStateMixin {
  List<int> _userSequence = [];
  bool _isShowingSequence = true;
  bool _isError = false; 
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _showSequence();
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
  
  void _showSequence() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _isShowingSequence = false);
      }
    });
  }

  void _handleTap(int number) {
    if (_isShowingSequence || _isError) return; 
    
    HapticFeedback.lightImpact();
    
    setState(() {
      _userSequence.add(number);
      
      int currentIndex = _userSequence.length - 1;
      if (_userSequence[currentIndex] != widget.challenge.sequence[currentIndex]) {
        _handleWrongSequence();
        return;
      }

      if (_userSequence.length == widget.challenge.length) {
        widget.onAnswer(List.from(_userSequence));
        _userSequence.clear();
      }
    });
  }

  void _handleWrongSequence() {
    HapticFeedback.heavyImpact(); 
    widget.onWrong?.call();
    
    setState(() {
      _isError = true;
    });
    
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _userSequence.clear();
          _isError = false;
          _isShowingSequence = true; 
        });
        _showSequence();
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      // 🔴 FIX: Reduced vertical padding
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // 🔴 FIX: Takes only needed space
        children: [
          // --- Sleek Category Badge ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppConstants.alarmColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppConstants.alarmColor.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.psychology_outlined, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'MEMORY CHALLENGE',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.alarmColor,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20), // 🔴 Reduced from 32
          
          // --- Header Text ---
          Text(
            _isError 
                ? 'Oops! Watch again...' 
                : (_isShowingSequence ? 'Memorize This!' : 'Repeat the Pattern'),
            style: GoogleFonts.poppins(
              fontSize: 22, // 🔴 Slightly smaller
              fontWeight: FontWeight.w600,
              color: _isError ? Colors.redAccent : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          
          const SizedBox(height: 16), // 🔴 Reduced from 24
          
          // --- Sequence Display / Progress Slots ---
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: (_isShowingSequence && !_isError) ? 1.0 + (_pulseController.value * 0.03) : 1.0,
                child: child,
              );
            },
            child: Wrap(
              spacing: 8, // 🔴 Tighter spacing
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(widget.challenge.length, (index) {
                final hasValue = _isShowingSequence || index < _userSequence.length;
                final valueText = _isShowingSequence 
                    ? widget.challenge.sequence[index].toString()
                    : (index < _userSequence.length ? _userSequence[index].toString() : '');
                
                Color slotColor = _isError 
                    ? Colors.redAccent.withOpacity(0.8) 
                    : (hasValue ? AppConstants.alarmColor : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)));
                    
                Color borderColor = _isError 
                    ? Colors.redAccent 
                    : (hasValue ? AppConstants.alarmColor : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1)));

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44, // 🔴 Slightly smaller boxes
                  height: 50,
                  decoration: BoxDecoration(
                    color: slotColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: 2),
                    boxShadow: _isError ? [
                      BoxShadow(color: Colors.redAccent.withOpacity(0.5), blurRadius: 12)
                    ] : (hasValue ? [
                      BoxShadow(color: AppConstants.alarmColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
                    ] : []),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    valueText,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: hasValue ? Colors.white : Colors.transparent,
                    ),
                  ),
                );
              }),
            ),
          ),
          
          const SizedBox(height: 28), // 🔴 Reduced from 48
          
          // --- Input Grid ---
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _isShowingSequence || _isError ? 0.3 : 1.0, 
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 10, // 🔴 Tighter spacing
              crossAxisSpacing: 10,
              childAspectRatio: 1.6, // 🔴 Adjusted ratio
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(9, (index) {
                final number = index + 1;
                return GestureDetector(
                  onTap: () => _handleTap(number),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Colors.white.withOpacity(0.1) : Colors.transparent),
                    ),
                    child: Center(
                      child: Text(
                        number.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 24, // 🔴 Slightly smaller
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}