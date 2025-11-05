import 'dart:ui';
import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette
  static const Color primaryViolet = Color(0xFFA259FF);
  static const Color primaryPurple = Color(0xFFB57CFF);
  static const Color backgroundColor = Color(0xFFF5F5F7);
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // Gradient
  static LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryViolet, primaryPurple],
      );

  static LinearGradient get backgroundGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF5F5F7),
          Colors.white,
        ],
      );

  // Text Styles
  static TextStyle get headlineLarge => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: white,
        letterSpacing: -0.5,
      );

  static TextStyle get headlineMedium => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: white,
      );

  static TextStyle get titleLarge => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: black,
      );

  static TextStyle get titleMedium => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: black,
      );

  static TextStyle get bodyLarge => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: black,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: black.withOpacity(0.7),
      );

  static TextStyle get labelLarge => const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: white,
      );

  // Shadows
  static List<BoxShadow> get glassShadow => [
        BoxShadow(
          color: primaryViolet.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 10),
          spreadRadius: -5,
        ),
        BoxShadow(
          color: white.withOpacity(0.8),
          blurRadius: 15,
          offset: const Offset(0, -5),
          spreadRadius: -5,
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: primaryViolet.withOpacity(0.2),
          blurRadius: 15,
          offset: const Offset(0, 8),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: primaryViolet.withOpacity(0.4),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: 0,
        ),
      ];

  // Glassmorphism Box Decoration
  static BoxDecoration glassDecoration({
    double borderRadius = 20,
    Color? borderColor,
  }) =>
      BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? white.withOpacity(0.3),
          width: 1.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            white.withOpacity(0.25),
            white.withOpacity(0.15),
          ],
        ),
        boxShadow: glassShadow,
      );

  // Glassmorphism with Backdrop Filter
  static Widget glassContainer({
    required Widget child,
    double borderRadius = 20,
    Color? borderColor,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor ?? white.withOpacity(0.3),
            width: 1.5,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              white.withOpacity(0.25),
              white.withOpacity(0.15),
            ],
          ),
          boxShadow: glassShadow,
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}

