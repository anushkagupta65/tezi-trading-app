import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const navy = Color(0xFF0B1F3A);
  static const navyLight = Color(0xFF1C3560);
  static const background = Color(0xFFF5F6FA);
  static const surface = Colors.white;
  static const gain = Color(0xFF12A150);
  static const loss = Color(0xFFD93025);
  static const textSecondary = Color(0xFF6B7280);
  static const divider = Color(0xFFE5E7EB);

  static Color forChange(num v) =>
      v > 0 ? gain : (v < 0 ? loss : textSecondary);
}
