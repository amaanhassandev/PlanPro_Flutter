import 'package:flutter/material.dart';

class AppColors {
  // Brand palette
  static const primary = Color(0xFF1F6FEB); // deep blue
  static const accent = Color(0xFFC7A86D); // soft gold
  static const ink = Color(0xFF0E0E0E); // onyx
  static const ivory = Color(0xFFFAFAF7);

  // Neutrals
  static const textPrimary = Color(0xFF121212);
  static const textSecondary = Color(0xFF6B7280);
  static const textMuted = Color(0xFF9CA3AF); // ← added
  static const border = Color(0xFFE5E7EB);

  // Backgrounds
  static const bgLight = Color(0xFFF7F9FC);
  static const bgCard = Colors.white;

  // Brand tints
  static const primarySoft = Color(0xFFEFF6FF); // light blue surface

  // Status
  static const success = Color(0xFF1F9D55);
  static const successBg = Color(0xFFE9F9EF); // light green bg

  static const danger = Color(0xFFEF4444);
  static const dangerBg = Color(0xFFFEE2E2); // light red bg

  static const warning = Color(0xFFF59E0B); // ← added
  static const warningBg = Color(0xFFFFF7ED); // ← added

  static const info = Color(0xFF3B82F6); // ← added (brand-ish blue)
  static const infoBg = Color(0xFFEFF6FF); // ← added

  // Utility
  static const shadow = Color(0x1F000000); // 12% black for shadows
  static const overlay = Color(0x66000000); // 40% black overlays

  // On-colors
  static const onPrimary = Colors.white;
}
