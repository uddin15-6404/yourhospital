import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF4E73DF);
  static const primaryDark = Color(0xFF224ABE);
  static const secondary = Color(0xFF858796);
  static const success = Color(0xFF1CC88A);
  static const info = Color(0xFF36B9CC);
  static const warning = Color(0xFFF6C23E);
  static const danger = Color(0xFFE74A3B);
  static const light = Color(0xFFF8F9FC);
  static const dark = Color(0xFF5A5C69);
}

class AppTheme {
  /// Height of every single-line input field.
  static const double inputHeight = 40;
  static ThemeData get light {
    final baseText = GoogleFonts.interTextTheme();
    final base = ThemeData(
      useMaterial3: false,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: const Color.fromARGB(255, 150, 133, 148),
        error: AppColors.danger,
        surface: AppColors.light,
        brightness: Brightness.light,
      ),
      textTheme: baseText.copyWith(
        titleMedium: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: baseText.titleMedium?.fontSize,
          color: baseText.titleMedium?.color,
        ),
      ),
    );

    return base.copyWith(
      extensions: const <ThemeExtension<dynamic>>[],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.dark,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
        iconTheme: const IconThemeData(color: AppColors.dark),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? const Color(0xFFFFE0E0)
              : const Color(0xFFF5F7FA),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(minHeight: inputHeight),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: GradientOutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFE0E0), Color(0xFFD3B2B2)],
          ),
          borderSide: const BorderSide(width: 1.3, color: Colors.transparent),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Custom border that paints a horizontal gradient when focused.
class GradientOutlineInputBorder extends OutlineInputBorder {
  final Gradient gradient;

  const GradientOutlineInputBorder({
    required this.gradient,
    super.borderRadius = BorderRadius.zero,
    super.borderSide,
    super.gapPadding,
  });

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart = 0.0,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;

    final rrect = borderRadius.resolve(textDirection).toRRect(rect);

    // Gradient stroke
    final gradientPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderSide.width;
    canvas.drawRRect(rrect, gradientPaint);

    // Solid stroke on top to ensure a crisp outline (e.g., black)
    final solidPaint = Paint()
      ..color = borderSide.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, borderSide.width / 2);
    canvas.drawRRect(rrect.deflate(borderSide.width * 0.25), solidPaint);
  }
}
