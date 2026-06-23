import 'package:flutter/material.dart';
import 'shimmer_box.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: double.infinity, height: 140, borderRadius: BorderRadius.circular(28)),
          const SizedBox(height: 32),
          Expanded(
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(), 
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              children: List.generate(4, (index) => ShimmerBox(borderRadius: BorderRadius.circular(24))),
            ),
          ),
        ],
      ),
    );
  }
}