import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool isDarkMode = false;

  static Color get bgPage => isDarkMode ? const Color(0xFF121212) : const Color(0xFFF3ECE4);        // App scaffold background
  static Color get bgCard => isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);        // Cards, sheets, bottom nav bar
  static Color get bgDark => isDarkMode ? const Color(0xFF000000) : const Color(0xFF141414);        // Photo-card overlay chips
  static Color get textPrimary => isDarkMode ? const Color(0xFFF5F5F5) : const Color(0xFF1A1A1A);   // Headings, names
  static Color get textSecondary => isDarkMode ? const Color(0xFF9E9E9E) : const Color(0xFF6B6B6B); // Sub-labels, meta text
  static const Color textOnDark = Color(0xFFFFFFFF);    // Text over photos
  static const Color brandPrimary = Color(0xFFC2185B);   // Primary accent - rose
  static const Color brandGradientStart = Color(0xFFE85D75); // Gradient start
  static const Color brandGradientEnd = Color(0xFFC2185B);   // Gradient end
  static const Color accentRed = Color(0xFFE63950);     // "ABOUT", eyebrows
  static const Color accentGreen = Color(0xFF2ECC71);   // Online-status dot, Live badge
  static const Color accentBlue = Color(0xFF3B9AE1);    // Match % badge dot
  static const Color accentGold = Color(0xFFE8A93B);    // Reply time dot, coins
  static Color get divider => isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFECE6DE);       // Hairline divider on cream bg
  static Color get dividerOnWhite => isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFF0F0F0); // Hairline divider inside white cards
  static Color get shadow => isDarkMode ? const Color(0x33000000) : const Color(0x1A000000);        // Card elevation shadow

  // Scrims
  static const List<Color> overlayScrim = [
    Colors.transparent,
    Colors.transparent,
    Color(0x99000000),
    Color(0xC0000000),
  ];
}
