import 'package:flutter/material.dart';

/// Centralized color palette for Mini TaskHub.
/// Matches the dark navy + gold accent theme from the Figma design.
abstract final class AppColors {
  // ── Background & Surface ──────────────────────────────────────────────────
  static const Color scaffold = Color(0xFF1A1E2C);
  static const Color card = Color(0xFF232837);
  static const Color cardLight = Color(0xFF2C3142);
  static const Color inputFill = Color(0xFF2C3142);

  // ── Accent ────────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFF5C842);
  static const Color accentLight = Color(0xFFFFF3CD);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textHint = Color(0xFF5A5E6E);

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFFF6B6B);
  static const Color success = Color(0xFF4CAF50);

  // ── Misc ──────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFF2E3344);
  static const Color shadow = Color(0x40000000);
}
