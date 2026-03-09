/// App color palettes: Light, Dark, AMOLED.
///
/// All colors derived from a primary seed using Material 3.
/// Uses the teal/cyan accent from UI/UX spec for a professional PDF look.
///
/// Reference: UI/UX Part 1 §2.1
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand Colors ──
  static const Color primarySeed = Color(0xFF0D7377); // Teal
  static const Color secondary = Color(0xFF2196F3); // Blue accent
  static const Color tertiary = Color(0xFFFF6B35); // Orange action
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE53935);

  // ── Light Theme ──
  static ColorScheme get lightScheme => ColorScheme.fromSeed(
        seedColor: primarySeed,
        brightness: Brightness.light,
        secondary: secondary,
        tertiary: tertiary,
        error: error,
      );

  // ── Dark Theme ──
  static ColorScheme get darkScheme => ColorScheme.fromSeed(
        seedColor: primarySeed,
        brightness: Brightness.dark,
        secondary: secondary,
        tertiary: tertiary,
        error: error,
      );

  // ── AMOLED Theme (true black) ──
  static ColorScheme get amoledScheme => darkScheme.copyWith(
        surface: Colors.black,
        onSurface: Colors.white,
      );

  // ── Reading Mode Colors ──
  static const Color nightBackground = Color(0xFF1A1A2E);
  static const Color nightText = Color(0xFFE0E0E0);
  static const Color sepiaBackground = Color(0xFFF4ECD8);
  static const Color sepiaText = Color(0xFF5B4636);

  // ── Annotation Colors ──
  static const List<Color> highlightColors = [
    Color(0xFFFFEB3B), // Yellow
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Blue
    Color(0xFFFF5722), // Orange
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
  ];

  static const List<Color> drawingColors = [
    Color(0xFF000000), // Black
    Color(0xFFE53935), // Red
    Color(0xFF1E88E5), // Blue
    Color(0xFF43A047), // Green
    Color(0xFFFF8F00), // Amber
    Color(0xFF8E24AA), // Purple
    Color(0xFFFFFFFF), // White
  ];
}
