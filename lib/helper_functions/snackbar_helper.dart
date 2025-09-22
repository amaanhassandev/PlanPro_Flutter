import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum SnackType { success, error, warning, info }

class SnackbarHelper {
  SnackbarHelper._();

  static void show(
    String title,
    String message, {
    SnackType type = SnackType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final config = _style(type);
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 14,
      backgroundColor: config.bgColor,
      colorText: config.fgColor,
      icon: Icon(config.icon, color: config.fgColor),
      duration: duration,
      shouldIconPulse: false,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      barBlur: 0,
    );
  }

  static void success(String title, String message) =>
      show(title, message, type: SnackType.success);

  static void error(String title, String message) =>
      show(title, message, type: SnackType.error);

  static void warning(String title, String message) =>
      show(title, message, type: SnackType.warning);

  static void info(String title, String message) =>
      show(title, message, type: SnackType.info);

  // --- Private style map ---
  static _SnackStyle _style(SnackType type) {
    switch (type) {
      case SnackType.success:
        return _SnackStyle(
          bgColor: const Color(0xFFE9F9EF),
          fgColor: const Color(0xFF166534),
          icon: Icons.check_circle_rounded,
        );
      case SnackType.error:
        return _SnackStyle(
          bgColor: const Color(0xFFFFEEF0),
          fgColor: const Color(0xFF991B1B),
          icon: Icons.error_rounded,
        );
      case SnackType.warning:
        return _SnackStyle(
          bgColor: const Color(0xFFFFF7E6),
          fgColor: const Color(0xFF92400E),
          icon: Icons.warning_amber_rounded,
        );
      case SnackType.info:
        return _SnackStyle(
          bgColor: const Color(0xFFEFF6FF),
          fgColor: const Color(0xFF1E40AF),
          icon: Icons.info_rounded,
        );
    }
  }
}

class _SnackStyle {
  final Color bgColor;
  final Color fgColor;
  final IconData icon;
  _SnackStyle(
      {required this.bgColor, required this.fgColor, required this.icon});
}

// SnackbarHelper.success("Saved", "Your profile was updated");
// SnackbarHelper.error("Failed", "Something went wrong");
// SnackbarHelper.warning("Heads up", "Please check your inputs");
// SnackbarHelper.info("Note", "We emailed you the details");
