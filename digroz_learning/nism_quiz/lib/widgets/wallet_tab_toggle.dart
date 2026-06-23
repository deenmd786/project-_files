import 'package:flutter/material.dart';

class WalletTabToggle extends StatelessWidget {
  final bool showTasksTab;
  final ValueChanged<bool> onTabChanged;

  const WalletTabToggle({
    Key? key,
    required this.showTasksTab,
    required this.onTabChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54, 
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: showTasksTab ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 300),
            curve: Curves.fastOutSlowIn, 
            child: FractionallySizedBox(
              widthFactor: 0.5, 
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque, 
                  onTap: () => onTabChanged(true),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                        fontWeight: FontWeight.w800, 
                        fontSize: 15,
                        letterSpacing: -0.3,
                        color: showTasksTab ? Colors.black87 : Colors.grey.shade500,
                      ),
                      child: const Text("Earn Free"),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTabChanged(false),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                        fontWeight: FontWeight.w800, 
                        fontSize: 15,
                        letterSpacing: -0.3,
                        color: !showTasksTab ? Colors.blueAccent : Colors.grey.shade500,
                      ),
                      child: const Text("Crystal Store"),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}