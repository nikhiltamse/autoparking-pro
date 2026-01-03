import 'package:flutter/material.dart';

/// Tech-Forward Color Palette
class AppColors {
  // Brand Colors - Cyber/Neon Theme
  static const Color primaryCyberBlue = Color(0xFF00D9FF);
  static const Color primaryDeep = Color(0xFF0099CC);
  static const Color secondaryNeonPurple = Color(0xFF9D4EDD);
  static const Color secondaryDeep = Color(0xFF7B2CBF);
  static const Color accentElectricGreen = Color(0xFF39FF14);
  static const Color accentPink = Color(0xFFFF006E);
  
  // Neutral Colors
  static const Color backgroundDark = Color(0xFF0A0E27);
  static const Color backgroundLight = Color(0xFF1A1F3A);
  static const Color surfaceDark = Color(0xFF1E2139);
  static const Color surfaceLight = Color(0xFF2A2F4C);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8B9C9);
  static const Color textTertiary = Color(0xFF6B6D84);
  static const Color textDisabled = Color(0xFF4A4C5E);
  
  // Status Colors
  static const Color success = Color(0xFF00FF88);
  static const Color error = Color(0xFFFF0055);
  static const Color warning = Color(0xFFFFAA00);
  static const Color info = Color(0xFF00D9FF);
  
  // Glassmorphism
  static const Color glassLight = Color(0x1AFFFFFF);
  static const Color glassMedium = Color(0x33FFFFFF);
  static const Color glassDark = Color(0x0DFFFFFF);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryCyberBlue, secondaryNeonPurple],
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryNeonPurple, accentPink],
  );
  
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentElectricGreen, primaryCyberBlue],
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundDark, backgroundLight],
  );
  
  // Shimmer Colors
  static const Color shimmerBase = Color(0xFF1E2139);
  static const Color shimmerHighlight = Color(0xFF2A2F4C);
  
  // Border Colors
  static const Color borderLight = Color(0xFF2A2F4C);
  static const Color borderMedium = Color(0xFF3A3F5C);
  static const Color borderFocus = primaryCyberBlue;
  
  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
  
  // Glow Effects
  static const Color glowCyber = Color(0x4D00D9FF);
  static const Color glowNeon = Color(0x4D9D4EDD);
  static const Color glowGreen = Color(0x4D39FF14);
}
