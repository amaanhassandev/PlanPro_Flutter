import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppText {
  // Headings
  static const h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    letterSpacing: .2,
  );
  static const h2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // Title/Subtitles
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const subtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // Body
  static const body = TextStyle(
    fontSize: 16,
    color: AppColors.textSecondary,
    height: 1.35,
  );
  static const bodyBold = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.35,
  );
  static const bodySmall = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
    height: 1.35,
  );
  static const muted = TextStyle(
    fontSize: 14,
    color: AppColors.textMuted, // ensure this exists in AppColors
    height: 1.35,
  );

  // Buttons / Links
  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  static const link = TextStyle(
    fontSize: 14,
    color: AppColors.primary,
    fontWeight: FontWeight.w600,
  );
  static const chip = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  // Meta
  static const caption = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
    height: 1.25,
  );
  static const overline = TextStyle(
    fontSize: 11,
    letterSpacing: 1.1,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
  );
}
