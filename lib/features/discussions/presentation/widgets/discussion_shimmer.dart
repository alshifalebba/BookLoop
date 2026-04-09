import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class DiscussionShimmer extends StatelessWidget {
  const DiscussionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      child: ShimmerLoading(
        isLoading: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const ShimmerPlaceholder(width: 40, height: 40, borderRadius: 20),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerPlaceholder(width: 100, height: 14),
                    const SizedBox(height: 4),
                    const ShimmerPlaceholder(width: 60, height: 10),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const ShimmerPlaceholder(width: 200, height: 20),
            const SizedBox(height: 12),
            const ShimmerPlaceholder(width: double.infinity, height: 14),
            const SizedBox(height: 6),
            const ShimmerPlaceholder(width: double.infinity, height: 14),
            const SizedBox(height: 20),
            Row(
              children: [
                const ShimmerPlaceholder(width: 40, height: 16),
                const Spacer(),
                const ShimmerPlaceholder(width: 60, height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
