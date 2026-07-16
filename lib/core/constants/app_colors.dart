import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF0A6DF5);
  static const Color primaryDark = Color(0xFF064BA0);
  static const Color primaryLight = Color(0xFF4A9AFF);
  static const Color accent = Color(0xFF00D4AA);
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color textMain = Color(0xFF1A1A2E);
  static const Color textGrey = Color(0xFF8E99A4);
  static const Color border = Color(0xFFE1E8EF);
  static const Color inputFill = Color(0xFFF0F4FA);
  static const Color error = Color(0xFFFF4757);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A6DF5), Color(0xFF00B4D8)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF064BA0), Color(0xFF0A6DF5)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00D4AA), Color(0xFF00B4D8)],
  );
}
