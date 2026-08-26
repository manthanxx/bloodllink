import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryRed = Color(0xFFC62828); // More professional deep red
  static const Color darkRed = Color(0xFF8E0000);
  static const Color lightRed = Color(0xFFFFEBEE);

  // Secondary Colors
  static const Color secondaryBlue = Color(0xFF1976D2);
  static const Color accentCyan = Color(0xFF00BCD4);

  // Neutral Colors
  static const Color background = Color(0xFFF8F9FA); // Softer off-white
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF263238); // Darker Blue-Grey for better readability
  static const Color textSecondary = Color(0xFF607D8B);
  static const Color textLight = Color(0xFF90A4AE);

  // Status Colors (Professional Palette)
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF0277BD);

  // Emergency
  static const Color emergency = Color(0xFFFF5252);
  
  // Specific Statuses
  static const Color requested = Colors.grey;
  static const Color searching = Colors.orange;
  static const Color available = Colors.blue;
  static const Color reserved = Colors.purple;
  static const Color collected = Colors.indigo;
  static const Color dispatched = Colors.teal;
  static const Color delivered = Colors.green;
}
