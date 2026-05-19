import 'package:flutter/material.dart';

/// Curated HSL-based color palette for CircleHub (JnU Deep Blue theme).
///
/// Light & dark surfaces are defined separately so that [AppTheme] can
/// compose them without any `if (isDark)` branching inside widgets.
abstract final class AppColors {
  // ─── Brand / Primary ─────────────────────────────────────────────────────
  /// Deep JnU Blue
  static const Color primary = Color(0xFF1A3A6B);
  static const Color primaryLight = Color(0xFF2D5AA3);
  static const Color primaryDark = Color(0xFF0F2240);

  /// Electric Accent (links, highlights)
  static const Color accent = Color(0xFF4B8EFF);

  // ─── Semantic ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF97316);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  // ─── Neutrals (Light Mode) ───────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEAEEF6);
  static const Color lightBorder = Color(0xFFD1D9E8);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);
  static const Color lightTextHint = Color(0xFF9CA3AF);

  // ─── Neutrals (Dark Mode) ────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E2D45);
  static const Color darkBorder = Color(0xFF2A3A55);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextHint = Color(0xFF4B5563);

  // ─── Glassmorphism (Dark Cards) ──────────────────────────────────────────
  static const Color glassLight = Color(0x1AFFFFFF); // white 10 %
  static const Color glassBorder = Color(0x33FFFFFF); // white 20 %
}
