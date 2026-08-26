import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFD32F2F); // Red for emergency/CTA
  static const Color accent = Color(0xFFFFA000); // Amber for highlights

  static const Color backgroundLight = Color(0xFFF5F5F5); // Light gray background
  static const Color backgroundDark = Color(0xFF1E1E1E); // Dark charcoal background (unused in light theme)
  static const Color cardBackground = Colors.white; // White for cards

  static const Color textPrimary = Color(0xFF212121); // Dark charcoal for primary text
  static const Color textSecondary = Color(0xFF757575); // Gray for secondary text
  static const Color textLight = Colors.white; // White for text on dark backgrounds

  static const Color success = Color(0xFF4CAF50); // Green for success
  static const Color error = Color(0xFFD32F2F); // Red for error (same as primary for consistency)
  static const Color warning = Color(0xFFFFA000); // Amber for warning

  static const Color divider = Color(0xFFE0E0E0); // Light gray for dividers
  static const Color iconColor = Color(0xFF757575); // Gray for icons

  // Specific blood-related colors
  static const Color bloodTypeO = Color(0xFFD32F2F); // Red
  static const Color bloodTypeA = Color(0xFFE57373); // Light Red
  static const Color bloodTypeB = Color(0xFFEF9A9A); // Lighter Red
  static const Color bloodTypeAB = Color(0xFFFFCDD2); // Very Light Red

  // Status colors
  static const Color statusPending = Color(0xFFFFA000); // Amber
  static const Color statusVerified = Color(0xFF4CAF50); // Green
  static const Color statusRejected = Color(0xFFD32F2F); // Red
  static const Color statusActive = Color(0xFF4CAF50); // Green for online
  static const Color statusInactive = Color(0xFF757575); // Gray for offline
}
