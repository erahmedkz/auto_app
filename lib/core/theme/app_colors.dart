import 'package:flutter/material.dart';

/// Premium Automotive Color Palette
/// Inspired by luxury car brands and modern automotive UI design
class AppColors {
  AppColors._();

  // ============================================
  // PRIMARY COLORS - Electric & Performance
  // ============================================

  /// Electric Blue - Main brand color
  static const Color electricBlue = Color(0xFF00D9FF);
  static const Color electricBlueLight = Color(0xFF33E3FF);
  static const Color electricBlueDark = Color(0xFF00A8CC);

  /// Neon Cyan - Accent color
  static const Color neonCyan = Color(0xFF00FFF5);
  static const Color neonCyanLight = Color(0xFF66FFF9);
  static const Color neonCyanDark = Color(0xFF00CCC4);

  /// Performance Red - Accent for important actions
  static const Color performanceRed = Color(0xFFFF0040);
  static const Color performanceRedLight = Color(0xFFFF3366);
  static const Color performanceRedDark = Color(0xFFCC0033);

  /// Racing Yellow - Warning/attention
  static const Color racingYellow = Color(0xFFFFD700);
  static const Color racingYellowLight = Color(0xFFFFE433);
  static const Color racingYellowDark = Color(0xFFCCAA00);

  /// Premium Gold - Luxury accent
  static const Color premiumGold = Color(0xFFD4AF37);
  static const Color premiumGoldLight = Color(0xFFE5C158);
  static const Color premiumGoldDark = Color(0xFFB8960F);

  /// Success Green - Confirmations
  static const Color successGreen = Color(0xFF00FF88);
  static const Color successGreenLight = Color(0xFF33FFAA);
  static const Color successGreenDark = Color(0xFF00CC6E);

  // ============================================
  // DARK THEME - Deep & Luxurious
  // ============================================

  /// Deep Black - Main background
  static const Color deepBlack = Color(0xFF0A0A0F);
  static const Color deepBlackLight = Color(0xFF12121A);
  static const Color deepBlackLighter = Color(0xFF1A1A25);

  /// Charcoal - Secondary background
  static const Color charcoal = Color(0xFF1E1E28);
  static const Color charcoalLight = Color(0xFF28283A);
  static const Color charcoalDark = Color(0xFF151520);

  /// Slate - Tertiary background
  static const Color slate = Color(0xFF2A2A3C);
  static const Color slateLight = Color(0xFF35354E);
  static const Color slateDark = Color(0xFF1F1F2E);

  // ============================================
  // LIGHT THEME - Clean & Premium
  // ============================================

  /// Pure White - Main background (light mode)
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8F9FA);
  static const Color lightGray = Color(0xFFF0F1F3);

  /// Silver - Secondary background (light mode)
  static const Color silver = Color(0xFFE8EAED);
  static const Color silverLight = Color(0xFFF2F3F5);
  static const Color silverDark = Color(0xFFD8DADD);

  // ============================================
  // TEXT COLORS
  // ============================================

  /// Dark Theme Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB0B3C1);
  static const Color textTertiaryDark = Color(0xFF6E7191);
  static const Color textDisabledDark = Color(0xFF4E5166);

  /// Light Theme Text
  static const Color textPrimaryLight = Color(0xFF0A0A0F);
  static const Color textSecondaryLight = Color(0xFF4E5166);
  static const Color textTertiaryLight = Color(0xFF6E7191);
  static const Color textDisabledLight = Color(0xFFB0B3C1);

  // ============================================
  // GRADIENT COLORS
  // ============================================

  /// Electric Blue Gradient
  static const LinearGradient electricGradient = LinearGradient(
    colors: [electricBlue, neonCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Performance Gradient
  static const LinearGradient performanceGradient = LinearGradient(
    colors: [performanceRed, Color(0xFFFF4466)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dark Gradient for backgrounds
  static const LinearGradient darkGradient = LinearGradient(
    colors: [deepBlack, charcoal],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Glass effect gradient
  static LinearGradient glassGradient = LinearGradient(
    colors: [
      Colors.white.withValues(alpha: 0.1),
      Colors.white.withValues(alpha: 0.05),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============================================
  // SEMANTIC COLORS
  // ============================================

  static const Color success = successGreen;
  static const Color warning = racingYellow;
  static const Color error = performanceRed;
  static const Color info = electricBlue;

  // ============================================
  // OVERLAY COLORS
  // ============================================

  static Color overlay(double opacity) =>
      Colors.black.withValues(alpha: opacity);
  static Color shimmer(double opacity) =>
      Colors.white.withValues(alpha: opacity);

  /// Glassmorphism overlay
  static Color glass(double opacity) => Colors.white.withValues(alpha: opacity);

  /// Backdrop blur overlay
  static Color backdrop(double opacity) => deepBlack.withValues(alpha: opacity);

  // ============================================
  // BORDER COLORS
  // ============================================

  static const Color borderDark = Color(0xFF2A2A3C);
  static const Color borderLight = Color(0xFFE8EAED);
  static Color borderGlow = electricBlue.withValues(alpha: 0.5);

  // ============================================
  // SHADOW COLORS
  // ============================================

  static Color shadowDark = Colors.black.withValues(alpha: 0.3);
  static Color shadowLight = Colors.black.withValues(alpha: 0.1);
  static Color glowShadow = electricBlue.withValues(alpha: 0.4);
  static Color neonGlow = neonCyan.withValues(alpha: 0.6);

  // ============================================
  // CAR CATEGORY COLORS
  // ============================================

  static const Color sedan = Color(0xFF4A90E2);
  static const Color suv = Color(0xFF7B68EE);
  static const Color coupe = Color(0xFFFF6B6B);
  static const Color hatchback = Color(0xFF4ECDC4);
  static const Color convertible = Color(0xFFFFA07A);
  static const Color truck = Color(0xFF95A5A6);
  static const Color van = Color(0xFF6C5CE7);
  static const Color sports = Color(0xFFFF0040);
  static const Color luxury = Color(0xFFFFD700);
  static const Color electric = Color(0xFF00FF88);

  // ============================================
  // HELPER METHODS
  // ============================================

  /// Get category color
  static Color getCategoryColor(String bodyType) {
    switch (bodyType.toLowerCase()) {
      case 'sedan':
        return sedan;
      case 'suv':
        return suv;
      case 'coupe':
        return coupe;
      case 'hatchback':
        return hatchback;
      case 'convertible':
        return convertible;
      case 'truck':
        return truck;
      case 'van':
        return van;
      case 'sports':
        return sports;
      case 'luxury':
        return luxury;
      case 'electric':
        return electric;
      default:
        return electricBlue;
    }
  }

  /// Get transmission color
  static Color getTransmissionColor(String transmission) {
    switch (transmission.toLowerCase()) {
      case 'automatic':
        return neonCyan;
      case 'manual':
        return electricBlue;
      case 'cvt':
        return successGreen;
      case 'dct':
        return performanceRed;
      default:
        return electricBlue;
    }
  }

  /// Get condition color
  static Color getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'new':
        return successGreen;
      case 'used':
        return electricBlue;
      case 'certified':
        return neonCyan;
      default:
        return electricBlue;
    }
  }
}
