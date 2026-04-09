import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class BookShimmer extends StatelessWidget {
  final bool isList;

  const BookShimmer({super.key, this.isList = false});

  @override
  Widget build(BuildContext context) {
    if (isList) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: ShimmerLoading(
          isLoading: true,
          child: Row(
            children: [
              const ShimmerPlaceholder(width: 80, height: 120, borderRadius: 8),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerPlaceholder(width: double.infinity, height: 18),
                    const SizedBox(height: 8),
                    const ShimmerPlaceholder(width: 150, height: 14),
                    const SizedBox(height: 12),
                    const ShimmerPlaceholder(width: 100, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      child: ShimmerLoading(
        isLoading: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: ShimmerPlaceholder(width: double.infinity, height: 200, borderRadius: 12),
            ),
            const SizedBox(height: 8),
            const ShimmerPlaceholder(width: double.infinity, height: 16),
            const SizedBox(height: 4),
            const ShimmerPlaceholder(width: 80, height: 12),
          ],
        ),
      ),
    );
  }
}
