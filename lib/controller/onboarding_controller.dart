// onboarding_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../screens/auth_screen/login_screen.dart';

class OnboardingController extends GetxController {
  final currentPage = 0.obs;
  final _box = GetStorage();

  static const String kOnboardKey = 'has_onboarded';

  void nextPage(PageController controller, int totalPages) {
    if (currentPage.value < totalPages - 1) {
      controller.nextPage(duration: 300.milliseconds, curve: Curves.easeInOut);
    } else {
      _completeOnboarding();
      Get.off(() => LoginScreen());
    }
  }

  void previousPage(PageController controller) {
    if (currentPage.value > 0) {
      controller.previousPage(
          duration: 300.milliseconds, curve: Curves.easeOut);
    }
  }

  void skip() {
    _completeOnboarding();
    Get.off(() => LoginScreen());
  }

  void _completeOnboarding() {
    _box.write(kOnboardKey, true);
  }
}
