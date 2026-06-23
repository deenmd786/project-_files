import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class WalletSkeleton extends StatelessWidget {
  const WalletSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Shimmer(
        gradient: LinearGradient(
          colors: [Colors.blueGrey.shade50, Colors.blueGrey.shade100, Colors.blueGrey.shade50],
          begin: const Alignment(-1.0, -0.5),
          end: const Alignment(1.0, 0.5),
        ),
        child: Column(
          children: [
            Row(children: [Expanded(child: _shimmerBox(height: 160)), const SizedBox(width: 15), Expanded(child: _shimmerBox(height: 160))]),
            const SizedBox(height: 24),
            _shimmerBox(height: 50, radius: 16),
            const SizedBox(height: 24),
            _shimmerBox(height: 90, radius: 24),
            const SizedBox(height: 16),
            _shimmerBox(height: 90, radius: 24),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({required double height, double radius = 15}) {
    return Container(height: height, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)));
  }
}