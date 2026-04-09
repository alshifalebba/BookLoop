import 'package:intl/intl.dart';

/// Utility functions used across the app.
///
/// Contains date formatting, string truncation, and other
/// small helpers that don't belong in any specific feature.
class Helpers {
  Helpers._();

  /// Format a DateTime to "Jan 5, 2025" style.
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// Human-friendly "time ago" string: "5m ago", "2h ago", "3d ago".
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('MMM d').format(date);
  }

  /// Truncate a string to [maxLength] characters and add "..." if needed.
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Build a star rating string like "★★★★☆" (for accessibility/alt text).
  static String starString(double rating) {
    final full = rating.floor();
    final hasHalf = rating - full >= 0.5;
    final empty = 5 - full - (hasHalf ? 1 : 0);
    return '${'★' * full}${hasHalf ? '½' : ''}${'☆' * empty}';
  }

  /// Capitalize the first letter of a string.
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Get user's first name from a full name string.
  static String firstName(String fullName) {
    return fullName.split(' ').first;
  }
}
