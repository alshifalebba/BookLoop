import 'package:flutter/material.dart';

/// BookLoop pastel design system.
///
/// A calm, positive palette inspired by modern reading apps.
/// These colors are used throughout the app for consistency.
///
/// Usage: `AppColors.primary`, `AppColors.background`, etc.
class AppColors {
  AppColors._(); // Prevent instantiation

  // ─── Primary Palette ───
  /// Main action color — buttons, active states, links
  static const Color primary = Color(0xFF7C4DFF);

  /// Light tint of primary — backgrounds, highlights
  static const Color primaryLight = Color(0xFFE8DEF8);

  /// Dark shade of primary — text emphasis, headers
  static const Color primaryDark = Color(0xFF4A148C);

  // ─── Accent Colors ───
  /// Powder blue — secondary cards, explore section
  static const Color accent = Color(0xFFD0E7FE);

  /// Blush pink — badges, notifications, review highlights
  static const Color accentPink = Color(0xFFFCE4EC);

  /// Warm cream — page backgrounds
  static const Color accentCream = Color(0xFFFFF8F0);

  // ─── Secondary Palette (Teal/Mint) ───
  /// Secondary theme color — accent cards, community elements
  static const Color secondary = Color(0xFF4DB6AC);
  static const Color secondaryLight = Color(0xFFB2DFDB);
  static const Color secondaryDark = Color(0xFF00796B);

  // ─── Backgrounds ───
  /// Main page background
  static const Color background = Color(0xFFFFF8F0);

  /// White card surfaces
  static const Color surface = Color(0xFFFFFFFF);

  /// Slightly tinted surface for nested cards
  static const Color surfaceLight = Color(0xFFF8F6FF);

  // ─── Text ───
  /// Primary heading/body text
  static const Color textPrimary = Color(0xFF2D2D2D);

  /// Secondary/subtitle text
  static const Color textSecondary = Color(0xFF757575);

  /// Hint/placeholder text
  static const Color textLight = Color(0xFFBDBDBD);

  /// Text on primary-colored backgrounds
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ─── Status ───
  static const Color success = Color(0xFF66BB6A);
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF64B5F6);

  // ─── Misc ───
  static const Color divider = Color(0xFFE8E8E8);
  static const Color shadow = Color(0x1A000000);
  static const Color starYellow = Color(0xFFFFD54F);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
}
