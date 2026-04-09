import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Centered loading spinner with consistent styling.
///
/// Used in: Every BLoC's "loading" state — auth, home, explore,
///          discussions, profile.
///
/// [size] — diameter of the spinner (default 40)
/// [color] — override the default primary color
class LoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;

  const LoadingIndicator({
    super.key,
    this.size = 40,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          color: color ?? AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }
}
