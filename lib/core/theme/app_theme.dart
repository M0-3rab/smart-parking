import 'package:flutter/material.dart';

class AppColors {
  static const Color brand = Color(0xFF334E77);
  static const Color brandDark = Color(0xFF1A2A4D);
  static const Color background = Color(0xFFF8FAFC);
  static const Color white = Colors.white;
  static const Color grey = Colors.grey;
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        primaryColor: AppColors.brand,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
      );
}
